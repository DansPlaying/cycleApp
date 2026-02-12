part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state when app starts
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading state during auth operations
class AuthLoading extends AuthState {
  final String? message;

  const AuthLoading({this.message});

  @override
  List<Object?> get props => [message];
}

/// User is authenticated
class AuthAuthenticated extends AuthState {
  final User user;
  final UserModel? userData;
  final bool requiresOnboarding;

  const AuthAuthenticated({
    required this.user,
    this.userData,
    this.requiresOnboarding = false,
  });

  @override
  List<Object?> get props => [user.uid, userData, requiresOnboarding];
}

/// User is not authenticated
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Auth error state
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Password reset email sent successfully
class AuthPasswordResetSent extends AuthState {
  final String email;

  const AuthPasswordResetSent(this.email);

  @override
  List<Object?> get props => [email];
}

/// Email link sent successfully
class AuthEmailLinkSent extends AuthState {
  final String email;

  const AuthEmailLinkSent(this.email);

  @override
  List<Object?> get props => [email];
}

/// Onboarding completed state
class AuthOnboardingCompleted extends AuthState {
  final User user;

  const AuthOnboardingCompleted(this.user);

  @override
  List<Object?> get props => [user.uid];
}
