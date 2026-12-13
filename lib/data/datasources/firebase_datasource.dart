import 'package:firebase_database/firebase_database.dart';

/// Raw Firebase Realtime Database CRUD operations.
class FirebaseDatasource {
  final DatabaseReference _db;

  FirebaseDatasource({DatabaseReference? root})
    : _db = root ?? FirebaseDatabase.instance.ref();

  static bool _persistenceEnabled = false;

  /// Enable disk persistence for offline support. Call once at app start.
  static Future<void> enablePersistence() async {
    if (!_persistenceEnabled) {
      FirebaseDatabase.instance.setPersistenceEnabled(true);
      FirebaseDatabase.instance.setPersistenceCacheSizeBytes(10000000); // 10MB
      _persistenceEnabled = true;
    }
  }

  /// Repeatable profile completion must never replace a user's collections.
  Future<void> initializeUser(String uid, String username) async {
    await _db.child('users/$uid/username').set(username);
  }

  /// Get all sticker states for a user's album.
  Future<Map<String, bool>> getAlbumStickers(String uid, String albumId) async {
    final snapshot = await _db.child('users/$uid/albums/$albumId').get();
    if (!snapshot.exists) return {};
    return _parseStickers(snapshot.value);
  }

  /// Update a single sticker's collected state.
  Future<void> updateSticker(
    String uid,
    String albumId,
    String stickerId,
    bool collected,
  ) async {
    await _db.child('users/$uid/albums/$albumId/$stickerId').set(collected);
  }

  /// Update only the supplied stickers in one atomic, offline-capable write.
  Future<void> updateStickers(
    String uid,
    String albumId,
    Map<String, bool> stickers,
  ) async {
    await _db.child('users/$uid/albums/$albumId').update(stickers);
  }

  /// Get the username for a UID.
  Future<String?> getUsername(String uid) async {
    final snapshot = await _db.child('users/$uid/username').get();
    return snapshot.value as String?;
  }

  /// A private, authenticated request; fulfilment remains a manual support task.
  Future<void> requestAccountDeletion(String uid) async {
    await _db
        .child('deletionRequests/$uid')
        .runTransaction(
          (current) => current == null
              ? Transaction.success({'requestedAt': ServerValue.timestamp})
              : Transaction.abort(),
          applyLocally: false,
        );
  }

  /// Listen to sticker changes for a specific album in real-time.
  Stream<Map<String, bool>> watchAlbumStickers(String uid, String albumId) {
    return _db.child('users/$uid/albums/$albumId').onValue.map((event) {
      if (event.snapshot.value == null) return <String, bool>{};
      return _parseStickers(event.snapshot.value);
    });
  }

  // ─── Migration ─────────────────────────────────────────────

  /// Read old-format card data.
  Future<Map<String, bool>> getLegacyCards(String uid) async {
    final snapshot = await _db.child('users/$uid/cards').get();
    if (!snapshot.exists) return {};
    return _parseStickers(snapshot.value);
  }

  /// Import missing legacy entries atomically; newer values always win.
  /// Keep the source for rollback and retries after offline restarts.
  Future<void> migrateLegacyCards(String uid) async {
    final legacy = await getLegacyCards(uid);
    // Import only catalogue IDs; retain the original source for rollback.
    legacy.removeWhere((key, _) {
      final id = int.tryParse(key);
      return id == null || id < 1 || id > 432 || '$id' != key;
    });
    if (legacy.isEmpty) return;

    await _db.child('users/$uid/albums/wc2026').runTransaction((value) {
      final Map<String, Object?> current;
      if (value == null) {
        current = {};
      } else if (value is Map) {
        current = {
          for (final entry in value.entries) entry.key.toString(): entry.value,
        };
      } else if (value is List) {
        current = {
          for (var i = 0; i < value.length; i++)
            if (value[i] != null) '$i': value[i],
        };
      } else {
        throw const FormatException(
          'Unexpected album data; legacy source retained.',
        );
      }
      var changed = false;
      for (final entry in legacy.entries) {
        if (!current.containsKey(entry.key)) {
          current[entry.key] = entry.value;
          changed = true;
        }
      }
      return changed ? Transaction.success(current) : Transaction.abort();
    }, applyLocally: false);
  }

  // ─── Parsing ───────────────────────────────────────────────

  /// Parse sticker data from Firebase, handling both List and Map formats.
  Map<String, bool> _parseStickers(dynamic data) {
    final Map<String, bool> stickers = {};

    if (data is List) {
      for (int i = 0; i < data.length; i++) {
        if (data[i] != null) {
          stickers[i.toString()] = data[i] == true;
        }
      }
    } else if (data is Map) {
      data.forEach((key, value) {
        stickers[key.toString()] = value == true;
      });
    }

    return stickers;
  }
}
