import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Guest collections keep their UID when connected to a new Google account.
class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth;
  final Future<AuthCredential> Function() _googleCredential;
  User? _user;
  AuthCredential? _existingGoogleCredential;
  bool _isLoading = false;
  bool _disposed = false;
  String? _error;
  static Future<void>? _googleInitialization;

  AuthService({
    FirebaseAuth? auth,
    Future<AuthCredential> Function()? googleCredential,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _googleCredential = googleCredential ?? _getGoogleCredential {
    _user = _auth.currentUser;
  }

  User? get user => _user;
  String? get username => isGuest ? null : _user?.displayName;
  bool get isLoggedIn => _user != null;
  bool get isGuest =>
      _user != null &&
      !_user!.providerData.any(
        (provider) => provider.providerId == 'google.com',
      );
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasGoogleConflict => _existingGoogleCredential != null;
  String get uid => _user!.uid;

  static Future<AuthCredential> _getGoogleCredential() async {
    final google = GoogleSignIn.instance;
    try {
      await (_googleInitialization ??= google.initialize());
    } catch (_) {
      _googleInitialization = null;
      rethrow;
    }
    await google.signOut();
    final account = await google.authenticate();
    final token = account.authentication.idToken;
    if (token == null) throw StateError('Google returned no ID token.');
    return GoogleAuthProvider.credential(idToken: token);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> continueAsGuest() async {
    if (isLoggedIn) return true;
    return _run(_auth.signInAnonymously);
  }

  Future<bool> signInWithGoogle() async {
    if (isLoggedIn && !isGuest) return false;
    return _run(() async {
      _existingGoogleCredential = null;
      final credential = await _googleCredential();
      final current = _user;
      if (current == null) return _auth.signInWithCredential(credential);
      try {
        return await current.linkWithCredential(credential);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'credential-already-in-use' ||
            e.code == 'email-already-in-use') {
          _existingGoogleCredential = credential;
        }
        rethrow;
      }
    });
  }

  /// Only called after the user confirms leaving their guest collection.
  Future<bool> openGoogleCollection() async {
    final credential = _existingGoogleCredential;
    if (credential == null) return false;
    return _run(() => _auth.signInWithCredential(credential));
  }

  Future<bool> _run(Future<UserCredential> Function() operation) async {
    if (_isLoading || _disposed) return false;
    _isLoading = true;
    _error = null;
    _notify();
    try {
      final result = await operation();
      if (_disposed) return false;
      final user = result.user;
      if (user == null) throw StateError('Authentication returned no user.');
      _user = user;
      _existingGoogleCredential = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = switch (e.code) {
        'operation-not-allowed' => 'This sign-in method is not enabled yet.',
        'network-request-failed' => 'Connection error. Check your internet.',
        'credential-already-in-use' || 'email-already-in-use' =>
          'This Google account already has a collection.',
        _ => 'Could not sign in. Please try again.',
      };
    } on GoogleSignInException catch (e) {
      _error = switch (e.code) {
        GoogleSignInExceptionCode.canceled => 'Google sign-in was canceled.',
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError =>
          'Google sign-in is not configured yet.',
        _ => 'Could not sign in. Please try again.',
      };
    } catch (_) {
      _error = 'Could not sign in. Please try again.';
    } finally {
      _isLoading = false;
      _notify();
    }
    return false;
  }

  void clearError() {
    if (_isLoading) return;
    _error = null;
    _existingGoogleCredential = null;
    _notify();
  }

  Future<void> logout() async {
    if (_isLoading || _disposed) throw StateError('Sign-in is in progress.');
    // Guests cannot sign back in; only connected accounts can log out.
    if (isGuest) throw StateError('Connect Google before signing out.');
    _isLoading = true;
    _notify();
    try {
      await _auth.signOut();
      _user = null;
      _error = null;
      _existingGoogleCredential = null;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
