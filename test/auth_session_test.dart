import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';
import 'package:stickr/services/auth_service.dart';

class _User extends Fake implements User {
  _User(this.uid, this.email);
  @override
  final String uid;
  @override
  final String email;
}

class _Credential extends Fake implements UserCredential {
  _Credential(this.user);
  @override
  final User user;
}

class _Auth extends Fake implements FirebaseAuth {
  @override
  User? currentUser;
  User nextUser = _User('A', 'alice@packvault.local');
  int creations = 0;
  int logins = 0;
  String? submittedEmail;
  Completer<void>? gate;

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    creations++;
    submittedEmail = email;
    await gate?.future;
    currentUser = nextUser;
    return _Credential(nextUser);
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    logins++;
    submittedEmail = email;
    await gate?.future;
    currentUser = nextUser;
    return _Credential(nextUser);
  }

  @override
  Future<void> signOut() async {
    currentUser = null;
  }
}

class _Profiles extends Fake implements FirebaseDatasource {
  final names = <String, String>{};
  final reads = <String, Completer<String?>>{};
  Object? failure;
  Completer<void>? writeGate;
  int writes = 0;

  @override
  Future<String?> getUsername(String uid) async =>
      reads[uid] == null ? names[uid] : await reads[uid]!.future;

  @override
  Future<void> initializeUser(String uid, String username) async {
    writes++;
    await writeGate?.future;
    if (failure != null) throw failure!;
    names[uid] = username;
  }
}

Future<void> settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Auth backend;
  late _Profiles profiles;
  late AuthService auth;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    backend = _Auth();
    profiles = _Profiles();
  });
  tearDown(() => auth.dispose());

  test(
    'registration rejects an oversized username before creating an account',
    () async {
      auth = AuthService(auth: backend, datasource: profiles);
      expect(await auth.register('a' * 65, 'password'), isFalse);
      expect(auth.error, 'Max 64 characters');
      expect(backend.creations, 0);
      expect(profiles.writes, 0);
      expect(auth.isLoading, isFalse);
    },
  );

  test('registration accepts the trimmed username maximum', () async {
    auth = AuthService(auth: backend, datasource: profiles);
    expect(await auth.register(' ${'a' * 64} ', 'password'), isTrue);
    await settle();
    expect(profiles.names['A'], 'a' * 64);
    expect(backend.creations, 1);
  });

  test('existing accounts with longer usernames can still sign in', () async {
    auth = AuthService(auth: backend, datasource: profiles);
    expect(await auth.login('a' * 65, 'password'), isTrue);
    await settle();
    expect(backend.logins, 1);
    expect(backend.submittedEmail, '${'a' * 65}@packvault.local');
  });

  test(
    'profile failure does not turn successful account creation into failure',
    () async {
      profiles.failure = StateError('permission-denied');
      auth = AuthService(auth: backend, datasource: profiles);
      expect(await auth.register(' Alice ', 'password'), isTrue);
      await settle();
      expect(auth.isLoggedIn, isTrue);
      expect(auth.uid, 'A');
      expect(auth.error, isNull);
      expect(backend.creations, 1);
      expect(backend.submittedEmail, 'alice@packvault.local');
    },
  );

  test(
    'registration completes while the profile write is still queued',
    () async {
      profiles.writeGate = Completer<void>();
      auth = AuthService(auth: backend, datasource: profiles);
      var completed = false;
      final registration = auth.register('Alice', 'password').then((value) {
        completed = value;
      });
      await settle();
      final completedBeforeAcknowledgement = completed;
      profiles.writeGate!.complete();
      await registration;
      expect(completedBeforeAcknowledgement, isTrue);
    },
  );

  test(
    'profile retry repairs the same UID without creating another account',
    () async {
      profiles.failure = StateError('permission-denied');
      auth = AuthService(auth: backend, datasource: profiles);
      expect(await auth.register('Alice', 'password'), isTrue);
      await settle();
      expect(auth.profileError, isNotNull);
      profiles.failure = null;
      await auth.retryProfile();
      expect(auth.uid, 'A');
      expect(profiles.names['A'], 'Alice');
      expect(auth.profileError, isNull);
      expect(auth.isProfileSyncing, isFalse);
      expect(backend.creations, 1);
    },
  );

  test(
    'a restored account repairs a missing profile from its compatible email',
    () async {
      backend.currentUser = _User('A', 'alice@packvault.local');
      auth = AuthService(auth: backend, datasource: profiles);
      await settle();
      expect(auth.isLoggedIn, isTrue);
      expect(auth.username, 'alice');
      expect(profiles.names['A'], 'alice');
      expect(backend.creations, 0);
    },
  );

  test(
    'the same UID logging in again invalidates the earlier username read',
    () async {
      backend.currentUser = _User('A', 'alice@packvault.local');
      final oldRead = Completer<String?>();
      profiles.reads['A'] = oldRead;
      auth = AuthService(auth: backend, datasource: profiles);
      await settle();
      await auth.logout();
      profiles.reads.remove('A');
      profiles.names['A'] = 'Current Alice';
      expect(await auth.login('Alice', 'password'), isTrue);
      await settle();
      oldRead.complete('Old Alice');
      await settle();
      expect(auth.username, 'Current Alice');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('username_A'), 'Current Alice');
    },
  );

  test('logout supersedes a pending authentication request', () async {
    backend.gate = Completer<void>();
    auth = AuthService(auth: backend, datasource: profiles);
    final login = auth.login('Alice', 'password');
    await auth.logout();
    expect(await auth.login('Bob', 'password'), isFalse);
    backend.gate!.complete();
    expect(await login, isFalse);
    expect(auth.isLoggedIn, isFalse);
    expect(backend.currentUser, isNull);
    expect(profiles.writes, 0);
  });

  test(
    'late account-A username cannot overwrite account-B display or cache',
    () async {
      backend.currentUser = _User('A', 'alice@packvault.local');
      profiles.reads['A'] = Completer<String?>();
      profiles.names['B'] = 'Bob';
      auth = AuthService(auth: backend, datasource: profiles);
      await settle();
      await auth.logout();
      backend.nextUser = _User('B', 'bob@packvault.local');
      expect(await auth.login('Bob', 'password'), isTrue);
      await settle();
      profiles.reads['A']!.complete('Alice');
      await settle();
      final prefs = await SharedPreferences.getInstance();
      expect(auth.uid, 'B');
      expect(auth.username, 'Bob');
      expect(prefs.getString('username_B'), 'Bob');
    },
  );

  test(
    'keyboard and button submissions share one in-flight auth operation',
    () async {
      backend.gate = Completer<void>();
      auth = AuthService(auth: backend, datasource: profiles);
      final first = auth.login('Alice', 'password');
      final duplicate = auth.register('Other', 'password');
      backend.gate!.complete();
      expect(await first, isTrue);
      expect(await duplicate, isFalse);
      expect(backend.logins, 1);
      expect(backend.creations, 0);
      await settle();
    },
  );
}
