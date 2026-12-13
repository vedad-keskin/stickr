import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/services/language_service.dart';

class _Database implements FirebaseDatasource {
  final streams = <String, StreamController<Map<String, bool>>>{};
  final legacyChecks = <String, Completer<void>>{};
  final watched = <String>[];
  final singleWrites = <String>[];
  final batchWrites = <({String uid, String albumId, Map<String, bool> values})>[];
  Completer<void>? pendingBatchWrite;
  Completer<void>? pendingSingleWrite;
  Object? writeFailure;
  int migrationChecks = 0;
  Map<String, bool> remote = {};
  Completer<Map<String, bool>>? readGate;
  Object? readFailure;
  int remoteReads = 0;

  @override
  Future<Map<String, bool>> getAlbumStickers(String uid, String albumId) async {
    remoteReads++;
    if (readFailure != null) throw readFailure!;
    return readGate == null ? Map.of(remote) : await readGate!.future;
  }

  StreamController<Map<String, bool>> stream(String uid, String album) =>
      streams.putIfAbsent(
        '$uid/$album',
        () => StreamController<Map<String, bool>>.broadcast(sync: true),
      );

  @override
  Stream<Map<String, bool>> watchAlbumStickers(String uid, String albumId) {
    watched.add('$uid/$albumId');
    return stream(uid, albumId).stream;
  }

  @override
  Future<void> migrateLegacyCards(String uid) async {
    migrationChecks++;
    await legacyChecks[uid]?.future;
  }

  @override
  Future<void> updateSticker(
    String uid,
    String albumId,
    String stickerId,
    bool collected,
  ) async {
    singleWrites.add('$uid/$albumId/$stickerId=$collected');
    await pendingSingleWrite?.future;
    if (writeFailure != null) throw writeFailure!;
  }

  @override
  Future<void> updateStickers(
    String uid,
    String albumId,
    Map<String, bool> stickers,
  ) async {
    batchWrites.add((uid: uid, albumId: albumId, values: Map.of(stickers)));
    await pendingBatchWrite?.future;
    if (writeFailure != null) throw writeFailure!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Database database;
  late CollectionService collection;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'stickers_A_paniniwc2026': jsonEncode({'p1': true, 'p2': false}),
      'stickers_B_wc2026': jsonEncode({'w1': false, 'w2': true}),
    });
    database = _Database();
    collection = CollectionService(datasource: database);
  });

  tearDown(() async {
    collection.dispose();
    for (final stream in database.streams.values) {
      await stream.close();
    }
  });

  test('restart drains edits in order across albums without waiting for cloud', () async {
    collection.startListening('A', 'paniniwc2026', 3);
    await _settle();
    database.pendingSingleWrite = Completer<void>();
    database.pendingBatchWrite = Completer<void>();
    final single = collection.toggleSticker('p2');
    final page = collection.collectPage('paniniwc2026', ['p3']);
    collection.stopListening();
    collection.startListening('B', 'wc2026', 2);
    await _settle();
    final other = collection.toggleSticker('w1');
    await collection.flushLocalWrites();
    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!),
      {'p1': true, 'p2': true, 'p3': true});
    expect(jsonDecode(prefs.getString('stickers_B_wc2026')!),
      {'w1': true, 'w2': true});
    // Reopening offline reads the same accepted state after the drain.
    collection.stopListening();
    await collection.preloadFromCache('A', 'paniniwc2026', 3);
    expect(collection.collectedCount, 3);
    database.pendingSingleWrite!.complete();
    database.pendingBatchWrite!.complete();
    await Future.wait([single, page, other]);
  });

  test('collect page batches only missing IDs and repeated taps do nothing', () async {
    collection.startListening('A', 'paniniwc2026', 4);
    await _settle();
    database.stream('A', 'paniniwc2026').add({
      'p1': true, 'p2': false, 'other': false,
    });
    await collection.collectPage('paniniwc2026', ['p1', 'p2', 'p3', 'p3']);
    await collection.collectPage('paniniwc2026', ['p1', 'p2', 'p3']);
    expect(database.batchWrites, hasLength(1));
    expect(database.batchWrites.single.uid, 'A');
    expect(database.batchWrites.single.albumId, 'paniniwc2026');
    expect(database.batchWrites.single.values, {'p2': true, 'p3': true});
    expect(database.singleWrites, isEmpty);
    expect(collection.stickers, {
      'p1': true, 'p2': true, 'p3': true, 'other': false,
    });
    await _settle();
    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!), collection.stickers);
  });

  test('pending offline page survives restart and a reconnect snapshot', () async {
    collection.startListening('A', 'paniniwc2026', 3);
    await _settle();
    database.pendingBatchWrite = Completer<void>();
    final edit = collection.collectPage('paniniwc2026', ['p1', 'p2', 'p3']);
    expect(collection.collectedCount, 3);
    await collection.collectPage('paniniwc2026', ['p1', 'p2', 'p3']);
    expect(database.batchWrites, hasLength(1));
    collection.stopListening();
    await collection.preloadFromCache('A', 'paniniwc2026', 3);
    expect(collection.stickers, {'p1': true, 'p2': true, 'p3': true});
    collection.startListening('A', 'paniniwc2026', 3);
    await _settle();
    database.stream('A', 'paniniwc2026').add({'p1': true, 'p2': true, 'p3': true});
    database.pendingBatchWrite!.complete();
    await edit;
    expect(collection.collectedCount, 3);
    expect(collection.syncError, isNull);
  });

  test('rejected page exposes a localized error, caches rollback and retries', () async {
    collection.dispose();
    final language = LanguageService(deviceLocale: const Locale('bs'));
    addTearDown(language.dispose);
    collection = CollectionService(datasource: database, strings: () => language.strings);
    collection.startListening('A', 'paniniwc2026', 2);
    await _settle();
    database.writeFailure = StateError('permission-denied');
    await collection.collectPage('paniniwc2026', ['p1', 'p2']);
    database.stream('A', 'paniniwc2026').add({'p1': true, 'p2': false});
    await _settle();
    expect(collection.syncError, 'Stranica nije sačuvana. Pokušajte ponovo.');
    expect(collection.isCollected('p2'), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!)['p2'], isFalse);
    await language.setLanguage('en');
    expect(collection.syncError, 'Could not save this page. Please try again.');
    database.writeFailure = null;
    await collection.collectPage('paniniwc2026', ['p1', 'p2']);
    expect(collection.syncError, isNull);
    expect(collection.isCollected('p2'), isTrue);
  });

  for (final uid in ['A', 'B']) {
    test('late page rejection cannot affect $uid after switching albums', () async {
      collection.startListening('A', 'paniniwc2026', 2);
      await _settle();
      database.pendingBatchWrite = Completer<void>();
      database.writeFailure = StateError('permission-denied');
      final edit = collection.collectPage('paniniwc2026', ['p1', 'p2']);
      collection.stopListening();
      collection.startListening(uid, 'wc2026', 2);
      await _settle();
      final before = Map.of(collection.stickers);
      database.pendingBatchWrite!.complete();
      await edit;
      expect(collection.syncError, isNull);
      expect(collection.stickers, before);
      expect(database.batchWrites.single.uid, 'A');
      expect(database.batchWrites.single.albumId, 'paniniwc2026');
      final prefs = await SharedPreferences.getInstance();
      expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!)['p2'], isTrue);
    });
  }

  test('collect page ignores inactive, loading, empty and mismatched albums', () async {
    await collection.collectPage('paniniwc2026', ['p2']);
    collection.startListening('A', 'paniniwc2026', 2);
    await collection.collectPage('paniniwc2026', ['p2']);
    await _settle();
    await collection.collectPage('wc2026', ['w1']);
    await collection.collectPage('paniniwc2026', []);
    expect(database.batchWrites, isEmpty);
    expect(collection.stickers, {'p1': true, 'p2': false});
  });

  test(
    'overview refresh sees remote changes without opening the album',
    () async {
      database.remote = {'p1': true, 'p2': true};
      final progress = await collection.loadAlbumProgress(
        'A',
        'paniniwc2026',
        2,
      );
      expect(progress['collected'], 2);
      expect(database.remoteReads, 1);
      expect(collection.activeAlbumId, isNull);
    },
  );

  test('an empty refreshed album clears its cached progress', () async {
    final progress = await collection.loadAlbumProgress('A', 'paniniwc2026', 2);
    expect(progress['collected'], 0);
    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!), isEmpty);
  });

  test('offline refresh keeps cached counts', () async {
    database.readFailure = StateError('offline');
    final progress = await collection.loadAlbumProgress('A', 'paniniwc2026', 2);
    expect(progress['collected'], 1);
  });

  testWidgets(
    'a stalled refresh is bounded and its late result cannot overwrite cache',
    (tester) async {
      database.readGate = Completer<Map<String, bool>>();
      final refresh = collection.loadAlbumProgress('A', 'paniniwc2026', 2);
      await tester.pump();
      await tester.pump();
      expect(database.remoteReads, 1);
      await tester.pump(const Duration(seconds: 9));
      expect((await refresh)['collected'], 1);
      database.readGate!.complete({'p1': true, 'p2': true});
      await tester.pump();
      final prefs = await SharedPreferences.getInstance();
      expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!), {
        'p1': true,
        'p2': false,
      });
    },
  );

  test(
    'a refresh finishing after an album opens cannot replace accepted edits',
    () async {
      database.readGate = Completer<Map<String, bool>>();
      final refresh = collection.loadAlbumProgress('A', 'paniniwc2026', 2);
      await _settle();
      collection.startListening('A', 'paniniwc2026', 2);
      await _settle();
      await collection.toggleSticker('p2');
      database.readGate!.complete({'p1': false, 'p2': false});
      expect((await refresh)['collected'], 2);
      final prefs = await SharedPreferences.getInstance();
      expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!), {
        'p1': true,
        'p2': true,
      });
    },
  );

  test(
    'editing remains available before export, and confirmed snapshots enable offline export',
    () async {
      collection.startListening('A', 'paniniwc2026', 2);
      await _settle();
      expect(collection.canExportMissing, isFalse);
      await collection.toggleSticker('p2');
      expect(collection.isCollected('p2'), isTrue);
      expect(collection.canExportMissing, isFalse);
      database.stream('A', 'paniniwc2026').add({'p1': true, 'p2': true});
      await _settle();
      expect(collection.canExportMissing, isTrue);
      collection.stopListening();
      await collection.preloadFromCache('A', 'paniniwc2026', 2);
      expect(collection.canExportMissing, isTrue);
      collection.startListening('B', 'paniniwc2026', 2);
      await _settle();
      expect(collection.canExportMissing, isFalse);
    },
  );

  test(
    'missing-list export waits for legacy import as well as the snapshot',
    () async {
      database.legacyChecks['A'] = Completer<void>();
      collection.startListening('A', 'wc2026', 2);
      await _settle();
      database.stream('A', 'wc2026').add({'w1': true});
      expect(collection.canExportMissing, isFalse);
      database.legacyChecks['A']!.complete();
      await _settle();
      expect(collection.canExportMissing, isTrue);
    },
  );

  test(
    'an uncached album accepts its first offline tap without a full write',
    () async {
      SharedPreferences.setMockInitialValues({});
      collection.startListening('A', 'paniniwc2026', 992);
      await _settle();
      expect(collection.isLoading, isFalse);
      database.pendingSingleWrite = Completer<void>();
      final edit = collection.toggleSticker('p1');
      expect(collection.isCollected('p1'), isTrue);
      expect(database.singleWrites, ['A/paniniwc2026/p1=true']);
      database.pendingSingleWrite!.complete();
      await edit;
    },
  );

  test('a delayed migration does not block the collection listener', () async {
    final delayed = Completer<void>();
    database.legacyChecks['A'] = delayed;
    collection.startListening('A', 'wc2026', 432);
    await _settle();
    final subscribed = database.watched.toList();
    delayed.complete();
    await _settle();
    expect(subscribed, ['A/wc2026']);
    expect(collection.isLoading, isFalse);
  });

  test('rapid offline toggles submit each intended state in order', () async {
    SharedPreferences.setMockInitialValues({});
    collection.startListening('A', 'paniniwc2026', 992);
    await _settle();
    database.pendingSingleWrite = Completer<void>();
    final edits = [for (var i = 0; i < 3; i++) collection.toggleSticker('p1')];
    expect(collection.isCollected('p1'), isTrue);
    expect(database.singleWrites, [
      'A/paniniwc2026/p1=true',
      'A/paniniwc2026/p1=false',
      'A/paniniwc2026/p1=true',
    ]);
    database.pendingSingleWrite!.complete();
    await Future.wait(edits);
  });

  test(
    'a visible write failure follows the selected language without changing progress',
    () async {
      collection.dispose();
      final language = LanguageService(deviceLocale: const Locale('bs'));
      collection = CollectionService(
        datasource: database,
        strings: () => language.strings,
      );
      collection.startListening('A', 'paniniwc2026', 2);
      await _settle();
      database.writeFailure = StateError('permission-denied');
      await collection.toggleSticker('p2');
      expect(
        collection.syncError,
        'Sličica p2 nije sačuvana. Pokušajte ponovo.',
      );
      final before = Map.of(collection.stickers);
      await language.setLanguage('en');
      expect(
        collection.syncError,
        'Could not save sticker p2. Please try again.',
      );
      expect(collection.stickers, before);
      language.dispose();
    },
  );

  test('a rejected write is visible and its SDK rollback is cached', () async {
    collection.startListening('A', 'paniniwc2026', 2);
    await _settle();
    database.writeFailure = StateError('permission-denied');
    await collection.toggleSticker('p2');
    database.stream('A', 'paniniwc2026').add({'p1': true, 'p2': false});
    await _settle();
    expect(collection.syncError, contains('Could not save sticker p2'));
    expect(collection.isCollected('p2'), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(
      jsonDecode(prefs.getString('stickers_A_paniniwc2026')!)['p2'],
      isFalse,
    );
    database.writeFailure = null;
    await collection.toggleSticker('p2');
    expect(collection.syncError, isNull);
  });

  test(
    'a late rejection cannot display an error in the next account',
    () async {
      collection.startListening('A', 'paniniwc2026', 2);
      await _settle();
      database.pendingSingleWrite = Completer<void>();
      database.writeFailure = StateError('permission-denied');
      final edit = collection.toggleSticker('p2');
      collection.stopListening();
      collection.startListening('B', 'wc2026', 2);
      await _settle();
      database.pendingSingleWrite!.complete();
      await edit;
      expect(collection.syncError, isNull);
      expect(collection.stickers, {'w1': false, 'w2': true});
    },
  );

  test('switching to an empty album clears previous IDs and counts', () async {
    await collection.preloadFromCache('A', 'paniniwc2026', 2);
    collection.startListening('A', 'wc2026', 2);
    expect(collection.stickers, isEmpty);
    await _settle();
    database.stream('A', 'wc2026').add({});
    expect(collection.stickers, isEmpty);
    expect(collection.collectedCount, 0);
    expect(collection.isLoading, isFalse);
  });

  test('an empty server snapshot clears a populated local cache', () async {
    await collection.preloadFromCache('A', 'paniniwc2026', 2);
    collection.startListening('A', 'paniniwc2026', 2);
    await _settle();
    database.stream('A', 'paniniwc2026').add({});
    await _settle();
    expect(collection.stickers, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!), isEmpty);
  });

  test(
    'accepted snapshot saves retain their original album ownership',
    () async {
      collection.startListening('A', 'paniniwc2026', 2);
      await _settle();
      database.stream('A', 'paniniwc2026').add({'p1': true, 'p2': true});
      collection.startListening('A', 'wc2026', 2);
      await _settle();

      final prefs = await SharedPreferences.getInstance();
      expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!), {
        'p1': true,
        'p2': true,
      });
      final newCache = prefs.getString('stickers_A_wc2026');
      expect(newCache == null || !newCache.contains('p1'), isTrue);
      expect(database.stream('A', 'paniniwc2026').hasListener, isFalse);
    },
  );

  test(
    'logout invalidates startup even when the same account logs in again',
    () async {
      final delayed = Completer<void>();
      database.legacyChecks['A'] = delayed;
      collection.startListening('A', 'wc2026', 2);
      await _settle();
      collection.stopListening();
      database.legacyChecks.remove('A');
      collection.startListening('A', 'wc2026', 2);
      await _settle();
      database.stream('A', 'wc2026').add({'new': true});
      delayed.complete();
      await _settle();

      expect(database.watched, ['A/wc2026', 'A/wc2026']);
      expect(collection.stickers, {'new': true});
    },
  );

  test('late account-A startup cannot replace account-B collection', () async {
    final delayed = Completer<void>();
    database.legacyChecks['A'] = delayed;
    collection.startListening('A', 'wc2026', 2);
    await _settle();
    collection.stopListening();
    collection.startListening('B', 'wc2026', 2);
    await _settle();
    delayed.complete();
    await _settle();

    expect(database.watched, ['A/wc2026', 'B/wc2026']);
    expect(collection.stickers, {'w1': false, 'w2': true});
    expect(database.stream('A', 'wc2026').hasListener, isFalse);
  });

  test('duplicate startup does not restart pending work', () async {
    final delayed = Completer<void>();
    database.legacyChecks['A'] = delayed;
    collection.startListening('A', 'wc2026', 2);
    collection.startListening('A', 'wc2026', 2);
    await _settle();
    delayed.complete();
    await _settle();
    expect(database.migrationChecks, 1);
    expect(database.watched, ['A/wc2026']);
  });

  test(
    'an accepted edit retains its owner while its acknowledgement waits',
    () async {
      collection.startListening('A', 'paniniwc2026', 2);
      await _settle();
      database.pendingSingleWrite = Completer<void>();
      final edit = collection.toggleSticker('p2');
      expect(collection.isCollected('p2'), isTrue);
      expect(database.singleWrites, ['A/paniniwc2026/p2=true']);
      collection.stopListening();
      collection.startListening('B', 'wc2026', 2);
      await _settle();

      final prefs = await SharedPreferences.getInstance();
      expect(jsonDecode(prefs.getString('stickers_A_paniniwc2026')!), {
        'p1': true,
        'p2': true,
      });
      database.pendingSingleWrite!.complete();
      await edit;
      expect(collection.stickers, {'w1': false, 'w2': true});
      expect(database.singleWrites, ['A/paniniwc2026/p2=true']);
    },
  );

  test('disposing invalidates delayed startup', () async {
    final delayed = Completer<void>();
    database.legacyChecks['A'] = delayed;
    final abandoned = CollectionService(datasource: database);
    abandoned.startListening('A', 'wc2026', 2);
    await _settle();
    abandoned.dispose();
    delayed.complete();
    await _settle();
    expect(database.watched, ['A/wc2026']);
    expect(database.stream('A', 'wc2026').hasListener, isFalse);
  });

  test(
    'stopping before the cache read completes leaves the service empty',
    () async {
      final preload = collection.preloadFromCache('A', 'paniniwc2026', 2);
      collection.stopListening();
      await preload;
      expect(collection.activeAlbumId, isNull);
      expect(collection.stickers, isEmpty);
      expect(database.watched, isEmpty);
    },
  );
}
