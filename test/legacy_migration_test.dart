import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';

class _Snapshot extends Fake implements DataSnapshot {
  _Snapshot(this.value);
  @override
  final Object? value;
  @override
  bool get exists => value != null;
}

class _Result extends Fake implements TransactionResult {}

class _Reference extends Fake implements DatabaseReference {
  _Reference(this.data, [this.path = '']);
  final Map<String, Object?> data;
  @override
  final String path;
  Object? concurrentValue;
  bool reject = false;
  bool? localEvents;
  int commits = 0;
  late _Reference transactionReference;

  @override
  DatabaseReference child(String path) {
    final child = _Reference(data, path);
    if (path.endsWith('/albums/wc2026')) {
      child.concurrentValue = concurrentValue;
      child.reject = reject;
      transactionReference = child;
    }
    return child;
  }

  @override
  Future<DataSnapshot> get() async => _Snapshot(data[path]);

  @override
  Future<void> set(Object? value) async {
    data[path] = value;
  }

  @override
  Future<TransactionResult> runTransaction(
    TransactionHandler handler, {
    bool applyLocally = true,
  }) async {
    localEvents = applyLocally;
    var result = handler(data[path]);
    if (concurrentValue != null) {
      data[path] = concurrentValue;
      result = handler(data[path]);
    }
    if (reject) throw StateError('permission-denied');
    if (!result.aborted) {
      data[path] = result.value;
      commits++;
    }
    return _Result();
  }
}

void main() {
  const legacyPath = 'users/A/cards';
  const targetPath = 'users/A/albums/wc2026';

  test(
    'profile completion writes only the username child and preserves progress',
    () async {
      final data = <String, Object?>{
        targetPath: {'1': true},
      };
      final source = FirebaseDatasource(root: _Reference(data));
      await source.initializeUser('A', 'Alice');
      await source.initializeUser('A', 'Alice');
      expect(data, {
        targetPath: {'1': true},
        'users/A/username': 'Alice',
      });
    },
  );

  test(
    'legacy import fills gaps and preserves newer true and false values',
    () async {
      final data = <String, Object?>{
        legacyPath: {'1': true, '2': true, '3': false},
        targetPath: {'1': false, '4': true},
      };
      final root = _Reference(data);
      final source = FirebaseDatasource(root: root);
      await source.migrateLegacyCards('A');
      expect(data[targetPath], {'1': false, '2': true, '3': false, '4': true});
      expect(data[legacyPath], {'1': true, '2': true, '3': false});
      expect(root.transactionReference.localEvents, isFalse);
      await source.migrateLegacyCards('A');
      expect(root.transactionReference.commits, 0);
      expect(data[targetPath], {'1': false, '2': true, '3': false, '4': true});
    },
  );

  test(
    'a concurrent update is preserved when the transaction retries',
    () async {
      final data = <String, Object?>{
        legacyPath: {'1': true, '2': true},
      };
      final root = _Reference(data)..concurrentValue = {'1': false, '4': true};
      await FirebaseDatasource(root: root).migrateLegacyCards('A');
      expect(data[targetPath], {'1': false, '2': true, '4': true});
      expect(data[legacyPath], isNotNull);
    },
  );

  test(
    'failed import is recoverable and leaves source and target unchanged',
    () async {
      final data = <String, Object?>{
        legacyPath: {'1': true},
        targetPath: {'2': true},
      };
      final root = _Reference(data)..reject = true;
      final source = FirebaseDatasource(root: root);
      await expectLater(source.migrateLegacyCards('A'), throwsStateError);
      expect(data[legacyPath], {'1': true});
      expect(data[targetPath], {'2': true});
      root.reject = false;
      await source.migrateLegacyCards('A');
      expect(data[targetPath], {'1': true, '2': true});
    },
  );

  test('legacy numeric lists remain compatible', () async {
    final data = <String, Object?>{
      legacyPath: [true, null, true],
      targetPath: [null, true],
    };
    await FirebaseDatasource(root: _Reference(data)).migrateLegacyCards('A');
    expect(data[targetPath], {'1': true, '2': true});
    expect(data[legacyPath], [true, null, true]);
  });

  test('unknown legacy IDs are skipped without modifying the source', () async {
    final legacy = {
      '0': true,
      '01': true,
      '433': true,
      'FWC1': true,
      '1': true,
      '432': false,
    };
    final data = <String, Object?>{legacyPath: legacy};
    final source = FirebaseDatasource(root: _Reference(data));
    await source.migrateLegacyCards('A');
    expect(data[targetPath], {'1': true, '432': false});
    expect(data[legacyPath], same(legacy));
    expect(legacy.length, 6);
    await source.migrateLegacyCards('A');
    expect(data[targetPath], {'1': true, '432': false});
  });

  test(
    'an unknown-only legacy record does not create an empty album',
    () async {
      final data = <String, Object?>{
        legacyPath: {'0': true, '433': false},
      };
      await FirebaseDatasource(root: _Reference(data)).migrateLegacyCards('A');
      expect(data.containsKey(targetPath), isFalse);
      expect(data[legacyPath], {'0': true, '433': false});
    },
  );
}
