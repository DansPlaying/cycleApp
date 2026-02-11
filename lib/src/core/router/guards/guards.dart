import 'dart:developer';

import 'package:auto_route/auto_route.dart';
import 'package:cycleapp/src/features/auth/data/repositories/auth_repository.dart';

class AuthGuard extends AutoRouteGuard {
  final IAuthRepository _authRepository;

  AuthGuard(IAuthRepository authRepository)
      : _authRepository = authRepository;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) async {
    log('AuthGuard: checking authentication');

    final isAuthenticated = _authRepository.currentUser != null;

    if (isAuthenticated) {
      log('AuthGuard: user is authenticated');
      resolver.next(true);
    } else {
      log('AuthGuard: user is not authenticated, redirecting to login');
      resolver.next(false);
      // Navigation to login is handled by SplashScreen based on auth state
    }
  }
}
