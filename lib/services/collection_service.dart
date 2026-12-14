import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';
import 'package:stickr/core/localization/app_strings.dart';

/// Manages the user's sticker collection for a specific album.
///
/// Flow:
///   1. startListening(uid, albumId, totalStickers)
///   2. Load from SharedPreferences cache → show UI instantly
///   3. Subscribe to Firebase stream → replace local state
///   4. On toggleSticker: update optimistically + push to Firebase
class CollectionService extends ChangeNotifier {
  final FirebaseDatasource _datasource;
  final AppStrings Function()? _strings;

  CollectionService({
    FirebaseDatasource? datasource,
    AppStrings Function()? strings,
  }) : _datasource = datasource ?? FirebaseDatasource(),
       _strings = strings;

  Map<String, bool> _stickers = {};
  bool _isLoading = true;
  String? _uid;
  String? _activeAlbumId;
  int _totalStickers = 0;
  StreamSubscription? _subscription;
  int _generation = 0;
  bool _listening = false;
  String Function(AppStrings)? _syncError;
  bool _hasSnapshot = false;
  bool _migrationPending = false;
  // ponytail: one cache-write queue; split by album if storage throughput matters.
  Future<void> _localWrites = Future.value();
  int _localWriteRevision = 0;
  final _pendingLocal =
      <String, ({String data, bool complete, int revision})>{};

  bool _isCurrent(int generation, String uid, String albumId) =>
      generation == _generation && _uid == uid && _activeAlbumId == albumId;

  int _beginSession(
    String uid,
    String albumId,
    int totalStickers, {
    bool preserveState = false,
  }) {
    _generation++;
    _subscription?.cancel();
    _subscription = null;
    _listening = false;
    _syncError = null;
    _migrationPending = false;
    _uid = uid;
    _activeAlbumId = albumId;
    _totalStickers = totalStickers;
    if (!preserveState) {
      _stickers = {};
      _hasSnapshot = false;
      _isLoading = true;
    }
    return _generation;
  }

  Map<String, bool> get stickers => _stickers;
  bool get isLoading => _isLoading;
  String? get syncError =>
      _syncError?.call(_strings?.call() ?? AppStrings.english);
  bool get canExportMissing =>
      !_isLoading && _hasSnapshot && !_migrationPending && _syncError == null;
  String? get activeAlbumId => _activeAlbumId;
  int get collectedCount => _stickers.values.where((v) => v).length;
  int get totalStickers => _totalStickers;
  double get progress =>
      _totalStickers > 0 ? collectedCount / _totalStickers : 0;

  bool isCollected(String stickerId) => _stickers[stickerId] ?? false;

  // === Local Storage Keys ===
  static String _cacheKey(String uid, String albumId) =>
      'stickers_${uid}_$albumId';
  static String _completeCacheKey(String uid, String albumId) =>
      '${_cacheKey(uid, albumId)}_complete';

  /// Read cached progress for ANY album without changing active state.
  /// Returns {collected, total}. Used by AlbumSelectScreen for per-album counts.
  static Future<Map<String, int>> getCachedAlbumProgress(
    String uid,
    String albumId,
    int totalStickers,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_cacheKey(uid, albumId));
      if (jsonStr != null) {
        final Map<String, dynamic> decoded = json.decode(jsonStr);
        final collected = decoded.values.where((v) => v == true).length;
        return {'collected': collected, 'total': totalStickers};
      }
    } catch (e) {
      debugPrint('getCachedAlbumProgress error: $e');
    }
    return {'collected': 0, 'total': totalStickers};
  }

  /// Refresh an overview without activating an album or replacing live edits.
  /// Firebase may return its saved data offline; keep our cache on read failure.
  Future<Map<String, int>> loadAlbumProgress(
    String uid,
    String albumId,
    int totalStickers,
  ) async {
    Map<String, int>? liveProgress() =>
        _uid == uid && _activeAlbumId == albumId && !_isLoading
        ? {'collected': collectedCount, 'total': totalStickers}
        : null;
    final cached = await getCachedAlbumProgress(uid, albumId, totalStickers);
    final live = liveProgress();
    if (live != null) return live;
    try {
      unawaited(_migrateIfNeeded(uid, albumId));
      final stickers = await _datasource
          .getAlbumStickers(uid, albumId)
          .timeout(const Duration(seconds: 8));
      // The user may have opened/edited this album while the read was pending.
      final current = liveProgress();
      if (current != null) return current;
      await _saveAlbumToLocal(uid, albumId, stickers);
      final collected = stickers.values.where((v) => v).length;
      return {'collected': collected, 'total': totalStickers};
    } catch (e) {
      debugPrint('loadAlbumProgress error: $e');
      return liveProgress() ?? cached;
    }
  }

  /// Persist sticker map for a specific album (no active-album state required).
  Future<void> _saveAlbumToLocal(
    String uid,
    String albumId,
    Map<String, bool> stickers,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_uid == uid && _activeAlbumId == albumId) return;
      final Map<String, dynamic> encoded = stickers.map(
        (k, v) => MapEntry(k, v),
      );
      await Future.wait([
        prefs.setString(_cacheKey(uid, albumId), json.encode(encoded)),
        prefs.setBool(_completeCacheKey(uid, albumId), true),
      ]);
    } catch (e) {
      debugPrint('Album local save error: $e');
    }
  }

  /// Load stickers from SharedPreferences cache for instant startup display.
  Future<void> _loadFromLocal(
    String uid,
    String albumId,
    int generation,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_isCurrent(generation, uid, albumId)) return;
      final jsonStr = prefs.getString(_cacheKey(uid, albumId));
      if (jsonStr != null) {
        final Map<String, dynamic> decoded = json.decode(jsonStr);
        _stickers = decoded.map((k, v) => MapEntry(k, v == true));
        _hasSnapshot = prefs.getBool(_completeCacheKey(uid, albumId)) ?? false;
        debugPrint(
          'Loaded $collectedCount stickers from local cache ($albumId)',
        );
      }
    } catch (e) {
      debugPrint('Local load error: $e');
    }
    if (_isCurrent(generation, uid, albumId)) {
      // A new album is editable offline even without a previous server snapshot.
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Save current sticker state to SharedPreferences.
  void _saveToLocal() {
    final uid = _uid;
    final albumId = _activeAlbumId;
    if (uid == null || albumId == null) return;
    // Capture the accepted edit before awaiting storage, even if the user leaves.
    _queueLocalSave(_cacheKey(uid, albumId), (
      data: json.encode(_stickers),
      complete: _hasSnapshot,
    ));
  }

  void _queueLocalSave(String key, ({String data, bool complete}) snapshot) {
    final revision = ++_localWriteRevision;
    _pendingLocal[key] = (
      data: snapshot.data,
      complete: snapshot.complete,
      revision: revision,
    );
    _localWrites = _localWrites
        .then((_) async {
          final prefs = await SharedPreferences.getInstance();
          final saved = await Future.wait([
            prefs.setString(key, snapshot.data),
            prefs.setBool('${key}_complete', snapshot.complete),
          ]);
          if (saved.any((success) => !success)) {
            throw StateError('Collection cache write failed');
          }
          if (_pendingLocal[key]?.revision == revision)
            _pendingLocal.remove(key);
        })
        .catchError((Object error) {
          debugPrint('Local save error: $error');
        });
  }

  /// Drain accepted edits before a deliberate restart, without waiting for cloud sync.
  Future<void> flushLocalWrites() async {
    await _localWrites;
    for (final entry in Map.of(_pendingLocal).entries) {
      _queueLocalSave(entry.key, (
        data: entry.value.data,
        complete: entry.value.complete,
      ));
    }
    // Snapshots can enqueue another cache write while an earlier one completes.
    Future<void> writes;
    do {
      writes = _localWrites;
      await writes;
    } while (writes != _localWrites);
    if (_pendingLocal.isNotEmpty) {
      throw StateError('Could not save the collection before restarting');
    }
  }

  /// Pre-load cached collection data (call from splash before UI renders).
  /// This sets the initial state so AlbumSelectScreen never shows 0%.
  Future<void> preloadFromCache(
    String uid,
    String albumId,
    int totalStickers,
  ) async {
    final generation = _beginSession(uid, albumId, totalStickers);
    notifyListeners();
    await _loadFromLocal(uid, albumId, generation);
  }

  /// Start listening to sticker collection changes for the given album.
  void startListening(String uid, String albumId, int totalStickers) {
    // Includes startup in progress: the category screen may request it again.
    if (_uid == uid && _activeAlbumId == albumId && _listening) {
      return;
    }

    // Check if cache was pre-loaded (same uid+album, has data, not loading)
    final wasPreloaded =
        _uid == uid && _activeAlbumId == albumId && !_isLoading;

    final generation = _beginSession(
      uid,
      albumId,
      totalStickers,
      preserveState: wasPreloaded,
    );
    _listening = true;
    notifyListeners();
    unawaited(_startSession(uid, albumId, generation, wasPreloaded));
  }

  Future<void> _startSession(
    String uid,
    String albumId,
    int generation,
    bool wasPreloaded,
  ) async {
    if (!wasPreloaded) {
      await _loadFromLocal(uid, albumId, generation);
    }
    if (!_isCurrent(generation, uid, albumId)) return;
    _subscribeToFirebase(uid, albumId, generation);
    unawaited(_migrateIfNeeded(uid, albumId, generation: generation));
  }

  /// Subscribe to Firebase real-time updates for an album.
  void _subscribeToFirebase(String uid, String albumId, int generation) {
    _subscription = _datasource
        .watchAlbumStickers(uid, albumId)
        .listen(
          (firebaseStickers) {
            if (!_isCurrent(generation, uid, albumId)) return;
            _stickers = Map.of(firebaseStickers);
            _hasSnapshot = true;
            _saveToLocal();
            _isLoading = false;
            notifyListeners();
          },
          onError: (e) {
            if (!_isCurrent(generation, uid, albumId)) return;
            debugPrint('Collection stream error: $e');
            _listening = false;
            _syncError = (strings) => strings.text(
              'Could not load the latest collection. Reopen the collection to retry.',
            );
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  /// Migration never blocks editing and never removes the legacy source.
  Future<void> _migrateIfNeeded(
    String uid,
    String albumId, {
    int? generation,
  }) async {
    if (albumId != 'wc2026') return; // only migrate for the original album
    if (generation != null && _isCurrent(generation, uid, albumId)) {
      _migrationPending = true;
      notifyListeners();
    }
    try {
      await _datasource.migrateLegacyCards(uid);
    } catch (e) {
      debugPrint('Legacy import deferred; source retained: $e');
      if (generation != null && _isCurrent(generation, uid, albumId)) {
        _syncError = (strings) => strings.text(
          'Older progress could not be imported. Restart the app to retry.',
        );
        notifyListeners();
      }
    } finally {
      if (generation != null && _isCurrent(generation, uid, albumId)) {
        _migrationPending = false;
        notifyListeners();
      }
    }
  }

  /// Toggle a sticker's collected state.
  Future<void> toggleSticker(String stickerId) async {
    final uid = _uid;
    final albumId = _activeAlbumId;
    final generation = _generation;
    if (uid == null || albumId == null || _isLoading) return;

    final newState = !(_stickers[stickerId] ?? false);

    // Optimistic UI update + local cache
    _stickers[stickerId] = newState;
    _syncError = null;
    notifyListeners();
    _saveToLocal();

    // Push to Firebase
    try {
      await _datasource.updateSticker(uid, albumId, stickerId, newState);
    } catch (e) {
      // Firebase handles offline queuing and rejected-write rollback events.
      // A rejected write is not a queued retry: make the failure visible.
      debugPrint('Sticker write rejected: $e');
      if (_isCurrent(generation, uid, albumId)) {
        _syncError = (strings) => strings.text(
          'Could not save item {id}. Please try again.',
          {'id': stickerId},
        );
        notifyListeners();
      }
    }
  }

  /// Collect only missing stickers, retaining the page's album ownership.
  Future<void> collectPage(String albumId, Iterable<String> stickerIds) async {
    final uid = _uid;
    final generation = _generation;
    if (uid == null || _activeAlbumId != albumId || _isLoading) return;
    final updates = {
      for (final id in stickerIds)
        if (!isCollected(id)) id: true,
    };
    if (updates.isEmpty) return;

    _stickers.addAll(updates);
    _syncError = null;
    notifyListeners();
    _saveToLocal();

    try {
      await _datasource.updateStickers(uid, albumId, updates);
    } catch (e) {
      // As with single edits, Firebase emits rollback snapshots on rejection.
      debugPrint('Page write rejected: $e');
      if (_isCurrent(generation, uid, albumId)) {
        _syncError = (strings) =>
            strings.text('Could not save this page. Please try again.');
        notifyListeners();
      }
    }
  }

  /// Get collected count for a specific category's stickers.
  int collectedForCategory(List<String> stickerIds) {
    return stickerIds.where((id) => _stickers[id] == true).length;
  }

  /// Stop listening when user logs out or switches album.
  void stopListening() {
    _generation++;
    _listening = false;
    _syncError = null;
    _subscription?.cancel();
    _subscription = null;
    _stickers = {};
    _hasSnapshot = false;
    _uid = null;
    _activeAlbumId = null;
    _totalStickers = 0;
    _isLoading = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _generation++;
    _listening = false;
    _subscription?.cancel();
    super.dispose();
  }
}
