import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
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
  late _Auth backend;
  late AuthService auth;
  setUp(() {
    backend = _Auth();
    auth = AuthService(
      auth: backend,
      googleCredential: () async =>
          GoogleAuthProvider.credential(idToken: 'test'),
    );
  });
  tearDown(() => auth.dispose());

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
    auth = AuthService(auth: backend);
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
      expect(auth.username, 'Collector');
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
