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
        try {
          // Get user data from Firestore
          final userData = await _userRepository.getUser(user.uid);
          final requiresOnboarding =
              userData == null || !userData.onboardingCompleted;

          emit(AuthAuthenticated(
            user: user,
            userData: userData,
            requiresOnboarding: requiresOnboarding,
          ));
        } on FirebaseException catch (e) {
          emit(AuthError(_mapFirestoreError(e)));
          emit(const AuthUnauthenticated());
        } catch (e) {
          emit(AuthError('Error al cargar sesión: ${e.toString()}'));
          emit(const AuthUnauthenticated());
        }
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

  /// Send passwordless sign-in link
  Future<void> sendSignInLinkToEmail(String email) async {
    emit(const AuthLoading(message: 'Enviando enlace de acceso...'));

    final error = await _authRepository.sendSignInLinkToEmail(email: email);
    if (error != null) {
      emit(AuthError(error));
      return;
    }

    emit(AuthEmailLinkSent(email));
  }

  /// Complete passwordless sign-in using a received link
  Future<void> signInWithEmailLink({
    required String email,
    required String link,
  }) async {
    emit(const AuthLoading(message: 'Verificando enlace...'));

    final result = await _authRepository.signInWithEmailLink(
      email: email,
      link: link,
    );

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
      print('DEBUG: Starting onboarding completion for user ${user.uid}');

      // Ensure user document exists first
      var userData = await _userRepository.getUser(user.uid);
      print('DEBUG: Got user data: ${userData != null}');

      if (userData == null) {
        // Create user document if it doesn't exist
        print('DEBUG: Creating new user document');
        final newUser = UserModel.fromFirebaseUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );
        await _userRepository.createUser(newUser);
        print('DEBUG: User document created');
      }

      final cycleSettings = CycleSettings(
        averageCycleLength: cycleLength,
        averagePeriodLength: periodLength,
        lastPeriodStartDate: lastPeriodDate,
        trackingGoal: trackingGoal,
      );

      print('DEBUG: Updating cycle settings');
      await _userRepository.updateCycleSettings(user.uid, cycleSettings)
          .timeout(const Duration(seconds: 10), onTimeout: () {
        throw Exception('Timeout al guardar configuración. Verifica las reglas de Firestore.');
      });
      print('DEBUG: Cycle settings updated');

      if (notificationPreferences != null) {
        print('DEBUG: Updating notification preferences');
        await _userRepository.updateNotificationPreferences(
          user.uid,
          notificationPreferences,
        ).timeout(const Duration(seconds: 10), onTimeout: () {
          throw Exception('Timeout al guardar preferencias.');
        });
        print('DEBUG: Notification preferences updated');
      }

      print('DEBUG: Completing onboarding');
      await _userRepository.completeOnboarding(user.uid)
          .timeout(const Duration(seconds: 10), onTimeout: () {
        throw Exception('Timeout al completar onboarding.');
      });
      print('DEBUG: Onboarding marked complete');

      // Get updated user data
      print('DEBUG: Fetching updated user data');
      userData = await _userRepository.getUser(user.uid);
      print('DEBUG: Got updated user data: ${userData?.onboardingCompleted}');

      emit(AuthAuthenticated(
        user: user,
        userData: userData,
        requiresOnboarding: false,
      ));
      print('DEBUG: Emitted AuthAuthenticated with requiresOnboarding: false');
    } catch (e, stackTrace) {
      print('DEBUG: Error in completeOnboarding: $e');
      print('DEBUG: Stack trace: $stackTrace');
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
      // Keep the user authenticated with current state - don't re-fetch
      // This prevents loops when saves fail during onboarding
      final currentState = state;
      if (currentState is AuthAuthenticated) {
        emit(AuthAuthenticated(
          user: user,
          userData: currentState.userData,
          requiresOnboarding: currentState.requiresOnboarding,
        ));
      } else {
        // If we don't have previous authenticated state, fetch user data
        _userRepository.getUser(user.uid).then((userData) {
          emit(AuthAuthenticated(
            user: user,
            userData: userData,
            requiresOnboarding: userData == null || !userData.onboardingCompleted,
          ));
        }).catchError((e) {
          emit(const AuthUnauthenticated());
        });
      }
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
        return 'El servicio de datos no está disponible. Intenta de nuevo.';
      case 'deadline-exceeded':
        return 'La conexión tardó demasiado. Verifica tu internet y reintenta.';
      case 'permission-denied':
        return 'Permiso denegado. Revisa las reglas de Firestore.';
      case 'unauthenticated':
        return 'Tu sesión expiró. Inicia sesión nuevamente.';
      default:
        return 'Error de datos: ${e.message ?? e.code}';
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
