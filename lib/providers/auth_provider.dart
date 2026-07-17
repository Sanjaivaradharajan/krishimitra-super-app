import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/services/auth_service.dart';
import '../core/services/user_service.dart';
import '../core/utils/auth_error_mapper.dart';
import '../models/user_model.dart';

/// High-level auth state the UI reacts to.
enum AuthStatus {
  /// Still checking whether a session already exists (app just launched).
  unknown,

  /// No signed-in user.
  unauthenticated,

  /// Signed in, but the email address hasn't been verified yet.
  emailNotVerified,

  /// Signed in and verified — full app access.
  authenticated,
}

/// Central auth state holder. Wires together [AuthService] (Firebase
/// Auth) and [UserService] (Firestore profile), exposes a single
/// [AuthStatus] the UI can branch on, and persists a lightweight
/// cached copy of the profile for offline access.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final UserService _userService;

  AuthProvider({
    AuthService? authService,
    UserService? userService,
  })  : _authService = authService ?? AuthService(),
        _userService = userService ?? UserService() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _userModel;
  String? _errorMessage;
  bool _isBusy = false;
  bool _isOfflineProfile = false;

  AuthStatus get status => _status;
  UserModel? get userModel => _userModel;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _isBusy;
  bool get isOfflineProfile => _isOfflineProfile;
  fb_auth.User? get firebaseUser => _authService.currentUser;

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Reacts to Firebase Auth session changes — this is what powers
  /// both auto-login on app start and immediate sign-out handling.
  Future<void> _onAuthStateChanged(fb_auth.User? user) async {
    if (user == null) {
      _status = AuthStatus.unauthenticated;
      _userModel = null;
      await _clearCachedProfile();
      notifyListeners();
      return;
    }

    if (!user.emailVerified) {
      _status = AuthStatus.emailNotVerified;
      notifyListeners();
      return;
    }

    await _loadProfile(user.uid);
  }

  Future<void> _loadProfile(String uid) async {
    try {
      final profile = await _userService.getUserProfile(uid);
      if (profile != null) {
        _userModel = profile;
        _isOfflineProfile = false;
        _status = AuthStatus.authenticated;
        await _cacheProfile(profile);
      } else {
        // Auth account exists but no Firestore doc — treat as
        // unauthenticated rather than crash the app on a null profile.
        _status = AuthStatus.unauthenticated;
        _errorMessage = 'Your profile could not be found. Please sign up again.';
      }
    } catch (_) {
      // Likely offline — fall back to the cached profile if we have one
      // so the user isn't locked out just because of a bad connection.
      final cached = await _loadCachedProfile(uid);
      if (cached != null) {
        _userModel = cached;
        _isOfflineProfile = true;
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
        _errorMessage = 'Could not load your profile. Check your connection.';
      }
    }
    notifyListeners();
  }

  Future<void> _cacheProfile(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefKeyCachedProfile, jsonEncode(user.toCacheMap()));
      await prefs.setString(AppConstants.prefKeyUserId, user.uid);
      await prefs.setBool(AppConstants.prefKeyIsLoggedIn, true);
    } catch (_) {
      // Non-fatal: caching is a convenience, not a requirement.
    }
  }

  Future<UserModel?> _loadCachedProfile(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedUid = prefs.getString(AppConstants.prefKeyUserId);
      if (cachedUid != uid) return null;
      final raw = prefs.getString(AppConstants.prefKeyCachedProfile);
      if (raw == null) return null;
      return UserModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _clearCachedProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.prefKeyCachedProfile);
      await prefs.remove(AppConstants.prefKeyUserId);
      await prefs.setBool(AppConstants.prefKeyIsLoggedIn, false);
    } catch (_) {
      // Non-fatal.
    }
  }

  /// Signs up a brand-new farmer/admin account: creates the Firebase
  /// Auth user, writes their Firestore profile, and fires off the
  /// verification email. Returns true on success.
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String location,
    String role = AppConstants.roleFarmer,
  }) async {
    _setBusy(true);
    _errorMessage = null;
    try {
      final credential = await _authService.signUp(email: email, password: password);
      final uid = credential.user?.uid;
      if (uid == null) {
        throw Exception('Signup failed — no user id returned.');
      }

      final newUser = UserModel(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        location: location.trim(),
        role: role,
        createdAt: DateTime.now(),
      );
      await _userService.createUserProfile(newUser);
      await _authService.sendEmailVerification();

      _userModel = newUser;
      _status = AuthStatus.emailNotVerified;
      _setBusy(false);
      return true;
    } catch (e) {
      _errorMessage = AuthErrorMapper.message(e);
      _setBusy(false);
      return false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    _setBusy(true);
    _errorMessage = null;
    try {
      await _authService.signIn(email: email, password: password);
      // _onAuthStateChanged fires automatically and updates _status.
      _setBusy(false);
      return true;
    } catch (e) {
      _errorMessage = AuthErrorMapper.message(e);
      _status = AuthStatus.unauthenticated;
      _setBusy(false);
      return false;
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    _setBusy(true);
    _errorMessage = null;
    try {
      await _authService.sendPasswordResetEmail(email);
      _setBusy(false);
      return true;
    } catch (e) {
      _errorMessage = AuthErrorMapper.message(e);
      _setBusy(false);
      return false;
    }
  }

  Future<bool> resendVerificationEmail() async {
    _setBusy(true);
    _errorMessage = null;
    try {
      await _authService.sendEmailVerification();
      _setBusy(false);
      return true;
    } catch (e) {
      _errorMessage = AuthErrorMapper.message(e);
      _setBusy(false);
      return false;
    }
  }

  /// Call this when the user taps "I've verified my email" — re-checks
  /// verification status with Firebase and, if verified, loads the
  /// Firestore profile and flips status to authenticated.
  Future<bool> checkEmailVerified() async {
    _setBusy(true);
    final verified = await _authService.reloadAndCheckVerified();
    if (verified) {
      final uid = _authService.currentUser?.uid;
      if (uid != null) {
        await _loadProfile(uid);
      }
    }
    _setBusy(false);
    return verified;
  }

  Future<void> signOut() async {
    await _authService.signOut();
    // _onAuthStateChanged handles clearing state + cache.
  }
}
