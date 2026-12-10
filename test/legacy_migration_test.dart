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
        targetPath: {'s1': true},
      };
      final source = FirebaseDatasource(root: _Reference(data));
      await source.initializeUser('A', 'Alice');
      await source.initializeUser('A', 'Alice');
      expect(data, {
        targetPath: {'s1': true},
        'users/A/username': 'Alice',
      });
    },
  );

  test(
    'legacy import fills gaps and preserves newer true and false values',
    () async {
      final data = <String, Object?>{
        legacyPath: {'s1': true, 's2': true, 's3': false},
        targetPath: {'s1': false, 'new': true},
      };
      final root = _Reference(data);
      final source = FirebaseDatasource(root: root);
      await source.migrateLegacyCards('A');
      expect(data[targetPath], {
        's1': false,
        's2': true,
        's3': false,
        'new': true,
      });
      expect(data[legacyPath], {'s1': true, 's2': true, 's3': false});
      expect(root.transactionReference.localEvents, isFalse);
      await source.migrateLegacyCards('A');
      expect(root.transactionReference.commits, 0);
      expect(data[targetPath], {
        's1': false,
        's2': true,
        's3': false,
        'new': true,
      });
    },
  );

  test(
    'a concurrent update is preserved when the transaction retries',
    () async {
      final data = <String, Object?>{
        legacyPath: {'s1': true, 's2': true},
      };
      final root = _Reference(data)
        ..concurrentValue = {'s1': false, 'otherDevice': true};
      await FirebaseDatasource(root: root).migrateLegacyCards('A');
      expect(data[targetPath], {'s1': false, 's2': true, 'otherDevice': true});
      expect(data[legacyPath], isNotNull);
    },
  );

  test(
    'failed import is recoverable and leaves source and target unchanged',
    () async {
      final data = <String, Object?>{
        legacyPath: {'s1': true},
        targetPath: {'s2': true},
      };
      final root = _Reference(data)..reject = true;
      final source = FirebaseDatasource(root: root);
      await expectLater(source.migrateLegacyCards('A'), throwsStateError);
      expect(data[legacyPath], {'s1': true});
      expect(data[targetPath], {'s2': true});
      root.reject = false;
      await source.migrateLegacyCards('A');
      expect(data[targetPath], {'s1': true, 's2': true});
    },
  );

  test('legacy numeric lists remain compatible', () async {
    final data = <String, Object?>{
      legacyPath: [true, null, true],
      targetPath: [false, true],
    };
    await FirebaseDatasource(root: _Reference(data)).migrateLegacyCards('A');
    expect(data[targetPath], {'0': false, '1': true, '2': true});
    expect(data[legacyPath], [true, null, true]);
  });
}
