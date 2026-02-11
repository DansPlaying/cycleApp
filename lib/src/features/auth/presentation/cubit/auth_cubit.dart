import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cycleapp/src/data/models/user_model.dart';
import 'package:cycleapp/src/data/repositories/user_repository.dart';
import 'package:cycleapp/src/features/auth/data/repositories/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final IAuthRepository _authRepository;
  final IUserRepository _userRepository;
  StreamSubscription<User?>? _authSubscription;

  AuthCubit({
    required IAuthRepository authRepository,
    required IUserRepository userRepository,
  })  : _authRepository = authRepository,
        _userRepository = userRepository,
        super(const AuthInitial()) {
    _init();
  }

  void _init() {
    _authSubscription = _authRepository.authStateChanges.listen((user) async {
      if (user != null) {
        // Get user data from Firestore
        final userData = await _userRepository.getUser(user.uid);
        final requiresOnboarding =
            userData == null || !userData.onboardingCompleted;

        emit(AuthAuthenticated(
          user: user,
          userData: userData,
          requiresOnboarding: requiresOnboarding,
        ));
      } else {
        emit(const AuthUnauthenticated());
      }
    });
  }

  /// Check initial auth state
  Future<void> checkAuthState() async {
    emit(const AuthLoading(message: 'Verificando sesión...'));
    // The stream listener will handle the state update
    await Future.delayed(const Duration(milliseconds: 500));
    if (_authRepository.currentUser == null) {
      emit(const AuthUnauthenticated());
    }
  }

  /// Sign in with email and password
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading(message: 'Iniciando sesión...'));

    final result = await _authRepository.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (result.isFailure) {
      emit(AuthError(result.error!));
      return;
    }

    // Auth stream will emit the authenticated state
  }

  /// Create new account with email and password
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    emit(const AuthLoading(message: 'Creando cuenta...'));

    final result = await _authRepository.createUserWithEmailAndPassword(
      email: email,
      password: password,
      displayName: displayName,
    );

    if (result.isFailure) {
      emit(AuthError(result.error!));
      return;
    }

    // Auth stream will emit the authenticated state
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    emit(const AuthLoading(message: 'Conectando con Google...'));

    final result = await _authRepository.signInWithGoogle();

    if (result.isFailure) {
      emit(AuthError(result.error!));
      return;
    }

    // Auth stream will emit the authenticated state
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    emit(const AuthLoading(message: 'Enviando correo...'));

    final result = await _authRepository.sendPasswordResetEmail(email);

    if (result.isFailure) {
      emit(AuthError(result.error!));
      return;
    }

    emit(AuthPasswordResetSent(email));
  }

  /// Complete onboarding with cycle settings
  Future<void> completeOnboarding({
    required DateTime lastPeriodDate,
    required int cycleLength,
    required int periodLength,
    required TrackingGoal trackingGoal,
    NotificationPreferences? notificationPreferences,
  }) async {
    final user = _authRepository.currentUser;
    if (user == null) {
      emit(const AuthError('No hay usuario autenticado'));
      return;
    }

    emit(const AuthLoading(message: 'Guardando configuración...'));

    try {
      final cycleSettings = CycleSettings(
        averageCycleLength: cycleLength,
        averagePeriodLength: periodLength,
        lastPeriodStartDate: lastPeriodDate,
        trackingGoal: trackingGoal,
      );

      await _userRepository.updateCycleSettings(user.uid, cycleSettings);

      if (notificationPreferences != null) {
        await _userRepository.updateNotificationPreferences(
          user.uid,
          notificationPreferences,
        );
      }

      await _userRepository.completeOnboarding(user.uid);

      // Get updated user data
      final userData = await _userRepository.getUser(user.uid);

      emit(AuthAuthenticated(
        user: user,
        userData: userData,
        requiresOnboarding: false,
      ));
    } catch (e) {
      emit(AuthError('Error al guardar: ${e.toString()}'));
    }
  }

  /// Update user profile
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    final user = _authRepository.currentUser;
    if (user == null) return;

    emit(const AuthLoading(message: 'Actualizando perfil...'));

    try {
      await _authRepository.updateProfile(
        displayName: displayName,
        photoUrl: photoUrl,
      );

      // Reload user data
      await _authRepository.reloadUser();
      final userData = await _userRepository.getUser(user.uid);

      emit(AuthAuthenticated(
        user: _authRepository.currentUser!,
        userData: userData,
        requiresOnboarding: false,
      ));
    } catch (e) {
      emit(AuthError('Error al actualizar: ${e.toString()}'));
    }
  }

  /// Sign out
  Future<void> signOut() async {
    emit(const AuthLoading(message: 'Cerrando sesión...'));
    await _authRepository.signOut();
    // Auth stream will emit the unauthenticated state
  }

  /// Delete account
  Future<void> deleteAccount() async {
    emit(const AuthLoading(message: 'Eliminando cuenta...'));

    final result = await _authRepository.deleteAccount();

    if (result.isFailure) {
      emit(AuthError(result.error!));
      return;
    }

    emit(const AuthUnauthenticated());
  }

  /// Clear error state and return to appropriate state
  void clearError() {
    final user = _authRepository.currentUser;
    if (user != null) {
      _userRepository.getUser(user.uid).then((userData) {
        emit(AuthAuthenticated(
          user: user,
          userData: userData,
          requiresOnboarding: userData == null || !userData.onboardingCompleted,
        ));
      });
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
