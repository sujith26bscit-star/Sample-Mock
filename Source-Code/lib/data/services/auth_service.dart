import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_core/firebase_core.dart';

import '../models/user_profile.dart';

class AuthResult {
  const AuthResult._({
    required this.success,
    this.user,
    this.errorMessage,
    this.usedDemoFallback = false,
    this.verificationCodePreview,
  });

  factory AuthResult.success(
    UserProfile user, {
    bool usedDemoFallback = false,
    String? verificationCodePreview,
  }) =>
      AuthResult._(
        success: true,
        user: user,
        usedDemoFallback: usedDemoFallback,
        verificationCodePreview: verificationCodePreview,
      );

  factory AuthResult.failure(String message) =>
      AuthResult._(success: false, errorMessage: message);

  final bool success;
  final UserProfile? user;
  final String? errorMessage;
  final bool usedDemoFallback;

  /// Only populated in offline demo mode so users can test the 6-digit
  /// email-verification reset flow without an SMTP backend.
  final String? verificationCodePreview;
}

abstract class AuthService {
  bool get isFirebaseReady;
  UserProfile? get currentUser;

  Future<void> initialize();

  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<AuthResult> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  Future<AuthResult> sendPasswordResetEmail(String email);

  bool verifyResetCode({required String email, required String code});

  Future<AuthResult> completePasswordReset({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<void> signOut();
}

/// Firebase Authentication wrapper that safely degrades to an in-memory
/// session verifier when `google-services.json` / `firebase_options.dart`
/// has not yet been configured for this environment.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService();

  static const String demoEmail = 'demo@mendora.app';
  static const String demoPassword = 'Mendora123!';
  static const String demoName = 'Alex Morgan';
  static const String demoPhone = '+1 555 019 2834';

  bool _firebaseReady = false;
  UserProfile? _sessionUser;
  final Map<String, ({UserProfile profile, String passwordTag})> _localUsers =
      {};
  final Map<String, ({String code, DateTime expiresAt})> _pendingResetCodes =
      {};
  final Random _random = Random();

  @override
  bool get isFirebaseReady => _firebaseReady;

  @override
  UserProfile? get currentUser {
    if (_firebaseReady) {
      final fbUser = fb_auth.FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        return UserProfile(
          name: (fbUser.displayName?.trim().isNotEmpty ?? false)
              ? fbUser.displayName!.trim()
              : _nameFromEmail(fbUser.email ?? ''),
          email: fbUser.email ?? '',
          phone: fbUser.phoneNumber ?? '',
          createdAt: fbUser.metadata.creationTime ?? DateTime.now(),
        );
      }
    }
    return _sessionUser;
  }

  @override
  Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _firebaseReady = true;
    } catch (_) {
      // Missing google-services.json / firebase_options.dart; keep app functional
      // using the local demo fallback until Firebase is configured.
      _firebaseReady = false;
    }
  }

  void _ensureDemoUserSeeded() {
    _localUsers.putIfAbsent(
      demoEmail,
      () => (
        profile: UserProfile(
          name: demoName,
          email: demoEmail,
          phone: demoPhone,
          createdAt: DateTime.now(),
        ),
        passwordTag: _tag(demoPassword),
      ),
    );
  }

  @override
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_firebaseReady) {
      try {
        final credential =
            await fb_auth.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        final fbUser = credential.user;
        if (fbUser == null) {
          return AuthResult.failure('Unable to sign in. Please try again.');
        }
        final profile = UserProfile(
          name: (fbUser.displayName?.trim().isNotEmpty ?? false)
              ? fbUser.displayName!.trim()
              : _nameFromEmail(fbUser.email ?? normalizedEmail),
          email: fbUser.email ?? normalizedEmail,
          phone: fbUser.phoneNumber ?? '',
          createdAt: fbUser.metadata.creationTime ?? DateTime.now(),
        );
        _sessionUser = profile;
        return AuthResult.success(profile);
      } on fb_auth.FirebaseAuthException catch (e) {
        return AuthResult.failure(_mapFirebaseError(e.code));
      } catch (_) {
        return AuthResult.failure(
          'Sign-in failed. Check your connection and try again.',
        );
      }
    }

    _ensureDemoUserSeeded();
    final registered = _localUsers[normalizedEmail];
    if (registered != null && registered.passwordTag == _tag(password)) {
      _sessionUser = registered.profile;
      return AuthResult.success(registered.profile, usedDemoFallback: true);
    }

    return AuthResult.failure(
      'Invalid email or password. Try demo@mendora.app / Mendora123! in demo mode.',
    );
  }

  @override
  Future<AuthResult> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final cleanName = name.trim();
    final cleanPhone = phone.trim();

    if (_firebaseReady) {
      try {
        final credential =
            await fb_auth.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        final fbUser = credential.user;
        if (fbUser == null) {
          return AuthResult.failure(
            'Account could not be created. Please try again.',
          );
        }
        await fbUser.updateDisplayName(cleanName);
        final profile = UserProfile(
          name: cleanName,
          email: fbUser.email ?? normalizedEmail,
          phone: cleanPhone,
          createdAt: fbUser.metadata.creationTime ?? DateTime.now(),
        );
        _sessionUser = profile;
        return AuthResult.success(profile);
      } on fb_auth.FirebaseAuthException catch (e) {
        return AuthResult.failure(_mapFirebaseError(e.code));
      } catch (_) {
        return AuthResult.failure(
          'Registration failed. Check your connection and try again.',
        );
      }
    }

    _ensureDemoUserSeeded();
    if (_localUsers.containsKey(normalizedEmail)) {
      return AuthResult.failure('An account with this email already exists.');
    }

    final profile = UserProfile(
      name: cleanName,
      email: normalizedEmail,
      phone: cleanPhone,
      createdAt: DateTime.now(),
    );
    _localUsers[normalizedEmail] = (
      profile: profile,
      passwordTag: _tag(password),
    );
    _sessionUser = profile;
    return AuthResult.success(profile, usedDemoFallback: true);
  }

  @override
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (_firebaseReady) {
      try {
        await fb_auth.FirebaseAuth.instance
            .sendPasswordResetEmail(email: normalizedEmail);
        return AuthResult.success(
          UserProfile(
            name: _nameFromEmail(normalizedEmail),
            email: normalizedEmail,
            phone: '',
            createdAt: DateTime.now(),
          ),
        );
      } on fb_auth.FirebaseAuthException catch (e) {
        return AuthResult.failure(_mapFirebaseError(e.code));
      } catch (_) {
        return AuthResult.failure(
          'Could not send reset email right now. Please try again.',
        );
      }
    }

    _ensureDemoUserSeeded();
    if (!_localUsers.containsKey(normalizedEmail)) {
      return AuthResult.failure(
        'No account found for $normalizedEmail. Try demo@mendora.app or register first.',
      );
    }

    final code = (100000 + _random.nextInt(900000)).toString();
    _pendingResetCodes[normalizedEmail] = (
      code: code,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
    );

    return AuthResult.success(
      _localUsers[normalizedEmail]!.profile,
      usedDemoFallback: true,
      verificationCodePreview: code,
    );
  }

  @override
  bool verifyResetCode({required String email, required String code}) {
    final normalizedEmail = email.trim().toLowerCase();
    final entry = _pendingResetCodes[normalizedEmail];
    if (entry == null) return false;
    if (DateTime.now().isAfter(entry.expiresAt)) {
      _pendingResetCodes.remove(normalizedEmail);
      return false;
    }
    return entry.code == code.trim();
  }

  @override
  Future<AuthResult> completePasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (!verifyResetCode(email: normalizedEmail, code: code)) {
      return AuthResult.failure(
        'Invalid or expired verification code. Please request a new code.',
      );
    }

    if (newPassword.length < 8) {
      return AuthResult.failure('Password must be at least 8 characters.');
    }

    _ensureDemoUserSeeded();
    final existing = _localUsers[normalizedEmail];
    if (existing == null) {
      return AuthResult.failure('No account found for that email.');
    }

    _localUsers[normalizedEmail] = (
      profile: existing.profile,
      passwordTag: _tag(newPassword),
    );
    _pendingResetCodes.remove(normalizedEmail);

    return AuthResult.success(existing.profile, usedDemoFallback: true);
  }

  @override
  Future<void> signOut() async {
    _sessionUser = null;
    if (_firebaseReady) {
      await fb_auth.FirebaseAuth.instance.signOut();
    }
  }

  String _tag(String input) {
    // Non-cryptographic session verifier solely for offline demo mode.
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16);
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first;
    if (local.isEmpty) return 'Mendora User';
    return local
        .split(RegExp(r'[._-]+'))
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1)}')
        .join(' ');
  }

  String _mapFirebaseError(String code) {
    return switch (code) {
      'user-not-found' => 'No account found for that email address.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'invalid-credential' => 'Incorrect email or password.',
      'invalid-email' => 'That email address is not valid.',
      'user-disabled' => 'This account has been disabled.',
      'email-already-in-use' => 'An account already exists for that email.',
      'weak-password' => 'Choose a stronger password (8+ characters).',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      'network-request-failed' => 'Network error. Check your internet connection.',
      _ => 'Authentication error ($code). Please try again.',
    };
  }
}
