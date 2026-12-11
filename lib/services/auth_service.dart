import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';

/// Guest collections keep their UID when connected to a new Google account.
class AuthService extends ChangeNotifier {
  static const maxUsernameLength = 64;
  final FirebaseAuth _auth;
  final FirebaseDatasource _datasource;
  final Future<AuthCredential> Function() _googleCredential;
  User? _user;
  AuthCredential? _existingGoogleCredential;
  bool _isLoading = false;
  bool _disposed = false;
  String? _error;
  String? _username;
  String? _profileError;
  bool _profileLoaded = false;
  bool _profileLoading = false;
  bool _savingUsername = false;
  int _profileGeneration = 0;
  static Future<void>? _googleInitialization;

  AuthService({
    FirebaseAuth? auth,
    FirebaseDatasource? datasource,
    Future<AuthCredential> Function()? googleCredential,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _datasource = datasource ?? FirebaseDatasource(),
       _googleCredential = googleCredential ?? _getGoogleCredential {
    _user = _auth.currentUser;
    if (isLoggedIn && !isGuest) unawaited(loadProfile());
  }

  User? get user => _user;
  String? get username => isGuest ? null : _username;
  String? get profileError => _profileError;
  bool get isProfileLoading => _profileLoading;
  bool get needsUsername =>
      !isGuest && isLoggedIn && _profileLoaded && _username == null;
  bool get isLoggedIn => _user != null;
  bool get isGuest =>
      _user != null &&
      !_user!.providerData.any(
        (provider) => provider.providerId == 'google.com',
      );
  bool get isLoading => _isLoading || _savingUsername;
  String? get error => _error;
  bool get hasGoogleConflict => _existingGoogleCredential != null;
  String get uid => _user!.uid;

  static String? validateUsername(String value) {
    if (RegExp(r'[\x00-\x1f\x7f-\x9f\u2028\u2029]').hasMatch(value)) {
      return 'Username cannot contain control characters.';
    }
    final name = value.trim();
    if (name.length < 3) return 'Min 3 characters';
    if (name.length > maxUsernameLength) return 'Max 64 characters';
    return null;
  }

  bool _currentProfile(int generation, String uid) =>
      !_disposed && _profileGeneration == generation && _user?.uid == uid;

  void _resetProfile() {
    _profileGeneration++;
    _username = null;
    _profileError = null;
    _profileLoaded = false;
    _profileLoading = false;
    _savingUsername = false;
  }

  Future<void> _cacheUsername(String uid, String? name, int generation) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_currentProfile(generation, uid)) return;
      if (name == null) {
        await prefs.remove('username_$uid');
      } else {
        await prefs.setString('username_$uid', name);
      }
    } catch (_) {
      // Cloud confirmation remains authoritative if the local cache is full.
    }
  }

  Future<void> loadProfile() async {
    if (!isLoggedIn ||
        isGuest ||
        _profileLoading ||
        _savingUsername ||
        _disposed) {
      return;
    }
    final uid = _user!.uid;
    final generation = ++_profileGeneration;
    _profileLoading = true;
    _profileLoaded = false;
    _profileError = null;
    _notify();
    try {
      try {
        final prefs = await SharedPreferences.getInstance();
        if (!_currentProfile(generation, uid)) return;
        final cached = prefs.getString('username_$uid');
        if (_username == null &&
            cached != null &&
            validateUsername(cached) == null) {
          _username = cached.trim();
          _notify();
        }
      } catch (_) {
        // A cache failure must not prevent reading the cloud profile.
      }
      final name = await _datasource
          .getUsername(uid)
          .timeout(const Duration(seconds: 8));
      if (!_currentProfile(generation, uid)) return;
      _username = name != null && validateUsername(name) == null
          ? name.trim()
          : null;
      _profileLoaded = true;
      await _cacheUsername(uid, _username, generation);
    } catch (_) {
      if (_currentProfile(generation, uid)) {
        _profileError =
            'Could not load your username. Check your connection and retry.';
      }
    } finally {
      if (_currentProfile(generation, uid)) {
        _profileLoading = false;
        _notify();
      }
    }
  }

  Future<bool> saveUsername(String value) async {
    if (!isLoggedIn || isGuest || isLoading || _disposed) return false;
    final validation = validateUsername(value);
    if (validation != null) {
      _profileError = validation;
      _notify();
      return false;
    }
    // Never create a profile based on a failed lookup.
    if (!_profileLoaded && _username == null) return false;
    final uid = _user!.uid;
    final generation = ++_profileGeneration;
    final name = value.trim();
    _savingUsername = true;
    _profileLoading = false;
    _profileError = null;
    _notify();
    try {
      await _datasource
          .initializeUser(uid, name)
          .timeout(const Duration(seconds: 8));
      if (!_currentProfile(generation, uid)) return false;
      _username = name;
      _profileLoaded = true;
      await _cacheUsername(uid, name, generation);
      return _currentProfile(generation, uid);
    } catch (_) {
      if (_currentProfile(generation, uid)) {
        _profileError =
            'Could not confirm username save. Check your connection and retry.';
      }
      return false;
    } finally {
      if (_currentProfile(generation, uid)) {
        _savingUsername = false;
        _notify();
      }
    }
  }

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
    if (isLoading || _disposed) return false;
    _isLoading = true;
    _error = null;
    _notify();
    try {
      final result = await operation();
      if (_disposed) return false;
      final user = result.user;
      if (user == null) throw StateError('Authentication returned no user.');
      _user = user;
      _resetProfile();
      _existingGoogleCredential = null;
      if (!isGuest) unawaited(loadProfile());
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
    if (isLoading || _disposed) throw StateError('Sign-in is in progress.');
    // Guests cannot sign back in; only connected accounts can log out.
    if (isGuest) throw StateError('Connect Google before signing out.');
    _isLoading = true;
    _notify();
    try {
      await _auth.signOut();
      _user = null;
      _resetProfile();
      _error = null;
      _existingGoogleCredential = null;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> requestAccountDeletion() async {
    if (!isLoggedIn || isLoading || _disposed) return false;
    final uid = _user!.uid;
    _isLoading = true;
    _error = null;
    _notify();
    try {
      await _datasource
          .requestAccountDeletion(uid)
          .timeout(const Duration(seconds: 8));
      return !_disposed && _user?.uid == uid;
    } catch (_) {
      _error =
          'Could not confirm the deletion request. Check your connection and retry.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _profileGeneration++;
    super.dispose();
  }
}
