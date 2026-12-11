import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';
import 'package:stickr/services/auth_service.dart';

class _GoogleProvider extends Fake implements UserInfo {
  @override
  String get providerId => 'google.com';
}

class _User extends Fake implements User {
  _User(this.uid, {this.google = false});
  @override
  final String uid;
  bool google;
  int links = 0;
  Object? linkFailure;
  @override
  String? get displayName => google ? 'Collector' : null;
  @override
  List<UserInfo> get providerData => [if (google) _GoogleProvider()];
  @override
  Future<UserCredential> linkWithCredential(AuthCredential credential) async {
    links++;
    if (linkFailure != null) throw linkFailure!;
    google = true;
    return _Credential(this);
  }
}

class _Credential extends Fake implements UserCredential {
  _Credential(this.user);
  @override
  final User user;
}

class _Profiles extends Fake implements FirebaseDatasource {
  int deletionRequests = 0;
  @override
  Future<void> requestAccountDeletion(String uid) async {
    if (failure != null) throw failure!;
    deletionRequests++;
  }

  final names = <String, String>{};
  final reads = <String, Completer<String?>>{};
  Object? failure;
  int writes = 0;
  Completer<void>? writeGate;
  @override
  Future<String?> getUsername(String uid) async {
    if (failure != null) throw failure!;
    return reads[uid] == null ? names[uid] : await reads[uid]!.future;
  }

  @override
  Future<void> initializeUser(String uid, String name) async {
    writes++;
    await writeGate?.future;
    if (failure != null) throw failure!;
    names[uid] = name;
  }
}

Future<void> settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _Auth extends Fake implements FirebaseAuth {
  @override
  User? currentUser;
  final guest = _User('guest');
  final google = _User('google', google: true);
  int creations = 0;
  int logins = 0;
  Object? failure;
  Completer<void>? gate;
  @override
  Future<UserCredential> signInAnonymously() async {
    creations++;
    await gate?.future;
    if (failure != null) throw failure!;
    currentUser = guest;
    return _Credential(guest);
  }

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    logins++;
    if (failure != null) throw failure!;
    currentUser = google;
    return _Credential(google);
  }

  @override
  Future<void> signOut() async {
    if (failure != null) throw failure!;
    currentUser = null;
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
    auth = AuthService(
      auth: backend,
      datasource: profiles,
      googleCredential: () async =>
          GoogleAuthProvider.credential(idToken: 'test'),
    );
  });
  tearDown(() => auth.dispose());

  test(
    'guest deletion requests require a session and report retryable failure',
    () async {
      expect(await auth.requestAccountDeletion(), isFalse);
      await auth.continueAsGuest();
      profiles.failure = StateError('offline');
      expect(await auth.requestAccountDeletion(), isFalse);
      expect(
        auth.error,
        'Could not confirm the deletion request. Check your connection and retry.',
      );
      expect(auth.isLoading, isFalse);
      profiles.failure = null;
      expect(await auth.requestAccountDeletion(), isTrue);
      expect(profiles.deletionRequests, 1);
      expect(auth.isLoggedIn, isTrue);
    },
  );

  test(
    'username validation trims edges, supports Bosnian and rejects controls',
    () {
      expect(AuthService.validateUsername('  Čiča Šime  '), isNull);
      expect(AuthService.validateUsername('a' * 64), isNull);
      for (final name in ['', ' ', '\u00a0\u2003\u3000', ' ab ']) {
        expect(AuthService.validateUsername(name), 'Min 3 characters');
      }
      expect(AuthService.validateUsername('a' * 65), 'Max 64 characters');
      for (final code in [
        ...List.generate(32, (i) => i),
        ...List.generate(33, (i) => i + 127),
      ]) {
        expect(
          AuthService.validateUsername('A${String.fromCharCode(code)}B'),
          'Username cannot contain control characters.',
        );
      }
    },
  );

  test(
    'confirmed missing name prompts once; save is trimmed, cached and reused',
    () async {
      await auth.signInWithGoogle();
      await settle();
      expect(auth.needsUsername, isTrue);
      expect(await auth.saveUsername('  Čiča Šime  '), isTrue);
      expect(auth.username, 'Čiča Šime');
      expect(profiles.names['google'], 'Čiča Šime');
      expect(auth.needsUsername, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('username_google'), 'Čiča Šime');
      await auth.logout();
      await auth.signInWithGoogle();
      await settle();
      expect(auth.username, 'Čiča Šime');
      expect(auth.needsUsername, isFalse);
    },
  );

  test('failed lookup cannot show setup or write a replacement name', () async {
    profiles.failure = StateError('offline');
    await auth.signInWithGoogle();
    await settle();
    expect(auth.needsUsername, isFalse);
    expect(auth.profileError, isNotNull);
    expect(await auth.saveUsername('New name'), isFalse);
    expect(profiles.writes, 0);
    profiles.failure = null;
    profiles.names['google'] = 'Existing name';
    await auth.loadProfile();
    expect(auth.username, 'Existing name');
    expect(auth.profileError, isNull);
  });

  test(
    'restored cached name is usable offline and refreshes from another device',
    () async {
      auth.dispose();
      SharedPreferences.setMockInitialValues({
        'username_google': 'Cached name',
      });
      backend.currentUser = backend.google;
      profiles.failure = StateError('offline');
      auth = AuthService(auth: backend, datasource: profiles);
      await settle();
      expect(auth.username, 'Cached name');
      expect(auth.needsUsername, isFalse);
      profiles.failure = null;
      profiles.names['google'] = 'New device name';
      await auth.loadProfile();
      expect(auth.username, 'New device name');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('username_google'), 'New device name');
    },
  );

  test('username save failure keeps the old name and permits retry', () async {
    profiles.names['google'] = 'Original';
    await auth.signInWithGoogle();
    await settle();
    profiles.failure = StateError('permission-denied');
    expect(await auth.saveUsername('Changed'), isFalse);
    expect(auth.username, 'Original');
    expect(auth.profileError, isNotNull);
    profiles.failure = null;
    expect(await auth.saveUsername('Changed'), isTrue);
    expect(auth.username, 'Changed');
  });

  test(
    'late username reads cannot overwrite edits or another session',
    () async {
      profiles.names['google'] = 'Original';
      await auth.signInWithGoogle();
      await settle();
      final oldRead = Completer<String?>();
      profiles.reads['google'] = oldRead;
      final read = auth.loadProfile();
      await settle();
      expect(await auth.saveUsername('Edited'), isTrue);
      oldRead.complete('Old value');
      await read;
      expect(auth.username, 'Edited');
      final pending = Completer<String?>();
      profiles.reads['google'] = pending;
      final oldSession = auth.loadProfile();
      await auth.logout();
      await auth.continueAsGuest();
      pending.complete('Previous account');
      await oldSession;
      expect(auth.username, isNull);
      expect(auth.uid, 'guest');
    },
  );

  testWidgets(
    'a stalled lookup is bounded and late data cannot defeat a retry',
    (tester) async {
      profiles.reads['google'] = Completer<String?>();
      await auth.signInWithGoogle();
      await tester.runAsync(settle);
      await tester.pump(const Duration(seconds: 9));
      expect(auth.isProfileLoading, isFalse);
      expect(auth.needsUsername, isFalse);
      expect(auth.profileError, isNotNull);
      final oldRead = profiles.reads.remove('google')!;
      profiles.names['google'] = 'Fresh name';
      await auth.loadProfile();
      oldRead.complete('Late name');
      await tester.pump();
      expect(auth.username, 'Fresh name');
    },
  );

  test(
    'guest creation and repeated entry reuse the installation UID',
    () async {
      expect(await auth.continueAsGuest(), isTrue);
      expect(auth.uid, 'guest');
      expect(auth.isGuest, isTrue);
      expect(await auth.continueAsGuest(), isTrue);
      expect(backend.creations, 1);
    },
  );

  test('restoring a session needs no network or new anonymous account', () {
    auth.dispose();
    backend.currentUser = backend.guest;
    auth = AuthService(auth: backend, datasource: profiles);
    expect(auth.uid, 'guest');
    expect(backend.creations, 0);
  });

  test(
    'connecting Google retains the guest UID without a new sign-in',
    () async {
      await auth.continueAsGuest();
      expect(await auth.signInWithGoogle(), isTrue);
      expect(auth.uid, 'guest');
      expect(auth.isGuest, isFalse);
      await settle();
      expect(auth.username, isNull);
      expect(auth.needsUsername, isTrue);
      expect(backend.guest.links, 1);
      expect(backend.logins, 0);
      expect(backend.creations, 1);
    },
  );

  test('Google entry without a guest opens its existing collection', () async {
    expect(await auth.signInWithGoogle(), isTrue);
    expect(auth.uid, 'google');
    expect(backend.logins, 1);
    expect(backend.creations, 0);
  });

  test(
    'an existing Google collection never silently replaces the guest',
    () async {
      await auth.continueAsGuest();
      backend.guest.linkFailure = FirebaseAuthException(
        code: 'credential-already-in-use',
      );
      expect(await auth.signInWithGoogle(), isFalse);
      expect(auth.uid, 'guest');
      expect(auth.hasGoogleConflict, isTrue);
      expect(backend.logins, 0);
      auth.clearError();
      expect(auth.hasGoogleConflict, isFalse);
      expect(await auth.openGoogleCollection(), isFalse);
      expect(auth.uid, 'guest');
    },
  );

  test(
    'confirmed switch opens Google; failed switch keeps the guest and can retry',
    () async {
      await auth.continueAsGuest();
      backend.guest.linkFailure = FirebaseAuthException(
        code: 'credential-already-in-use',
      );
      await auth.signInWithGoogle();
      backend.failure = FirebaseAuthException(code: 'network-request-failed');
      expect(await auth.openGoogleCollection(), isFalse);
      expect(auth.uid, 'guest');
      expect(auth.hasGoogleConflict, isTrue);
      backend.failure = null;
      expect(await auth.openGoogleCollection(), isTrue);
      expect(auth.uid, 'google');
      expect(auth.hasGoogleConflict, isFalse);
    },
  );

  test(
    'canceled Google picker preserves the guest and permits retry',
    () async {
      auth.dispose();
      var canceled = true;
      auth = AuthService(
        auth: backend,
        datasource: profiles,
        googleCredential: () async {
          if (canceled) {
            throw const GoogleSignInException(
              code: GoogleSignInExceptionCode.canceled,
            );
          }
          return GoogleAuthProvider.credential(idToken: 'test');
        },
      );
      await auth.continueAsGuest();
      expect(await auth.signInWithGoogle(), isFalse);
      expect(auth.uid, 'guest');
      expect(auth.error, 'Google sign-in was canceled.');
      expect(auth.isLoading, isFalse);
      canceled = false;
      expect(await auth.signInWithGoogle(), isTrue);
    },
  );

  test('disabled anonymous sign-in is visible and retryable', () async {
    backend.failure = FirebaseAuthException(code: 'operation-not-allowed');
    expect(await auth.continueAsGuest(), isFalse);
    expect(auth.error, 'This sign-in method is not enabled yet.');
    expect(auth.isLoggedIn, isFalse);
    backend.failure = null;
    expect(await auth.continueAsGuest(), isTrue);
    expect(auth.error, isNull);
  });

  test(
    'duplicate submissions and logout cannot interrupt a pending sign-in',
    () async {
      backend.gate = Completer<void>();
      final first = auth.continueAsGuest();
      expect(await auth.continueAsGuest(), isFalse);
      expect(await auth.signInWithGoogle(), isFalse);
      await expectLater(auth.logout(), throwsStateError);
      backend.gate!.complete();
      expect(await first, isTrue);
      expect(backend.creations, 1);
      expect(backend.logins, 0);
    },
  );

  test(
    'guest logout is blocked; connected logout failure retains the session',
    () async {
      await auth.continueAsGuest();
      await expectLater(auth.logout(), throwsStateError);
      expect(auth.uid, 'guest');
      await auth.signInWithGoogle();
      backend.failure = StateError('sign-out failed');
      await expectLater(auth.logout(), throwsStateError);
      expect(auth.uid, 'guest');
      expect(auth.isLoading, isFalse);
      backend.failure = null;
      await auth.logout();
      expect(auth.isLoggedIn, isFalse);
    },
  );
}
