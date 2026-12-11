import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';

/// Authentication keeps the existing synthetic email mapping for old accounts.
/// Profile completion is recoverable and never blocks an authenticated session.
class AuthService extends ChangeNotifier {
  static const maxUsernameLength = 64;

  final FirebaseAuth _auth;
  final FirebaseDatasource _datasource;
  User? _user;
  String? _username;
  bool _isLoading = false;
  String? _error;
  String? _profileError;
  bool _isProfileSyncing = false;
  int _generation = 0;
  bool _disposed = false;

  User? get user => _user;
  String? get username => _username;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get error => _error;
  String? get profileError => _profileError;
  bool get isProfileSyncing => _isProfileSyncing;
  String get uid => _user!.uid;

  AuthService({FirebaseAuth? auth, FirebaseDatasource? datasource})
    : _auth = auth ?? FirebaseAuth.instance,
      _datasource = datasource ?? FirebaseDatasource() {
    _user = _auth.currentUser;
    _username = _user?.email?.split('@').first;
    if (_user != null) unawaited(retryProfile());
  }

  bool _isCurrent(int generation, String uid) =>
      !_disposed && generation == _generation && _user?.uid == uid;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  String _toEmail(String username) =>
      '${username.toLowerCase().trim()}@packvault.local';

  Future<void> _saveUsernameLocal(
    String uid,
    String username,
    int generation,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_isCurrent(generation, uid)) return;
      await prefs.setString('username_$uid', username);
    } catch (e) {
      debugPrint('Local username save failed: $e');
    }
  }

  Future<void> retryProfile() => _syncProfile();

  Future<void> _syncProfile({bool created = false}) async {
    final uid = _user?.uid;
    final generation = _generation;
    if (uid == null || _isProfileSyncing || _disposed) return;
    _isProfileSyncing = true;
    _profileError = null;
    _notify();
    try {
      if (!created) {
        final prefs = await SharedPreferences.getInstance();
        if (!_isCurrent(generation, uid)) return;
        _username = prefs.getString('username_$uid') ?? _username;
        _notify();
        final remoteName = await _datasource.getUsername(uid);
        if (!_isCurrent(generation, uid)) return;
        if (remoteName != null && remoteName.isNotEmpty) {
          _username = remoteName;
          await _saveUsernameLocal(uid, remoteName, generation);
          return;
        }
      }
      if (!_isCurrent(generation, uid)) return;
      final name = _username;
      if (name == null || name.isEmpty) {
        throw StateError('No username available for profile completion.');
      }
      await _datasource.initializeUser(uid, name);
    } catch (e) {
      debugPrint('Profile completion deferred: $e');
      if (_isCurrent(generation, uid)) {
        _profileError =
            'Your account is ready, but your profile could not be saved.';
      }
    } finally {
      if (_isCurrent(generation, uid)) {
        _isProfileSyncing = false;
        _notify();
      }
    }
  }

  Future<bool> login(String username, String password) =>
      _authenticate(username, password, registering: false);

  Future<bool> register(String username, String password) =>
      _authenticate(username, password, registering: true);

  Future<bool> _authenticate(
    String username,
    String password, {
    required bool registering,
  }) async {
    if (_isLoading || _disposed || isLoggedIn) return false;
    // Keep old account names usable for sign-in; limit new registrations.
    if (registering && username.trim().length > maxUsernameLength) {
      _error = 'Max $maxUsernameLength characters';
      _notify();
      return false;
    }
    final generation = ++_generation;
    _isLoading = true;
    _error = null;
    _profileError = null;
    _isProfileSyncing = false;
    _notify();
    try {
      final email = _toEmail(username);
      final credential = registering
          ? await _auth.createUserWithEmailAndPassword(
              email: email,
              password: password,
            )
          : await _auth.signInWithEmailAndPassword(
              email: email,
              password: password,
            );
      if (_disposed) return false;
      if (generation != _generation) {
        // New logins stay blocked until this obsolete operation finishes.
        await _auth.signOut();
        return false;
      }
      _user = credential.user;
      if (_user == null) throw StateError('Authentication returned no user.');
      _username = username.trim();
      final uid = _user!.uid;
      await _saveUsernameLocal(uid, _username!, generation);
      if (!_isCurrent(generation, uid)) return false;
      unawaited(_syncProfile(created: registering));
      return true;
    } on FirebaseAuthException catch (e) {
      if (generation == _generation) {
        _error = switch (e.code) {
          'email-already-in-use' => 'Username already taken.',
          'weak-password' => 'Password too weak (min 6 characters).',
          'user-not-found' ||
          'invalid-credential' ||
          'wrong-password' => 'User not found or wrong password.',
          _ =>
            registering
                ? 'Registration failed. Please try again.'
                : 'Login failed. Please try again.',
        };
      }
    } catch (e) {
      if (generation == _generation) {
        _error = 'Connection error. Check your internet.';
      }
      debugPrint('Authentication failed: $e');
    } finally {
      _isLoading = false;
      _notify();
    }
    return false;
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      _notify();
    }
  }

  Future<void> logout() async {
    final generation = ++_generation;
    await _auth.signOut();
    if (_disposed || generation != _generation) return;
    _user = null;
    _username = null;
    _profileError = null;
    _isProfileSyncing = false;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
