import 'package:firebase_auth/firebase_auth.dart';

/// Result wrapper for auth operations
class AuthResult {
  final User? user;
  final String? error;
  final bool requiresOnboarding;

  AuthResult({
    this.user,
    this.error,
    this.requiresOnboarding = false,
  });

  bool get isSuccess => user != null && error == null;
  bool get isFailure => error != null;
}

/// Abstract interface for authentication operations
abstract class IAuthRepository {
  /// Get current user
  User? get currentUser;

  /// Stream of authentication state changes
  Stream<User?> get authStateChanges;

  /// Sign in with email and password
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Create a new user with email and password
  Future<AuthResult> createUserWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  });

  /// Sign in with Google
  Future<AuthResult> signInWithGoogle();

  /// Send email link for passwordless sign-in
  Future<String?> sendSignInLinkToEmail({
    required String email,
  });

  /// Complete email link sign-in
  Future<AuthResult> signInWithEmailLink({
    required String email,
    required String link,
  });

  /// Send password reset email
  Future<AuthResult> sendPasswordResetEmail(String email);

  /// Sign out
  Future<void> signOut();

  /// Update user profile
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
  });

  /// Delete account
  Future<AuthResult> deleteAccount();

  /// Reload user data
  Future<void> reloadUser();
}
