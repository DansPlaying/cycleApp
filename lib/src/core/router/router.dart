import 'package:auto_route/auto_route.dart';
import 'package:cycleapp/src/core/depedency_injection/dependency_injection.dart';
import 'package:cycleapp/src/core/router/guards/guards.dart';
import 'package:cycleapp/src/core/router/router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRouter extends RootStackRouter {
  late final AuthGuard authGuard;

  AppRouter() {
    authGuard = sl<AuthGuard>();
  }

  @override
  RouteType get defaultRouteType => const RouteType.material();

  @override
  List<AutoRoute> get routes => [
        // Splash screen - initial route
        AutoRoute(
          path: '/',
          page: SplashRoute.page,
          initial: true,
        ),

        // Auth routes (unauthenticated)
        AutoRoute(path: '/login', page: LoginRoute.page),
        AutoRoute(path: '/signup', page: SignupRoute.page),
        AutoRoute(path: '/forgot-password', page: ForgotPasswordRoute.page),
        AutoRoute(path: '/onboarding', page: OnboardingRoute.page),

        // Main app routes (authenticated)
        AutoRoute(
          path: '/app',
          page: MainRoute.page,
          guards: [authGuard],
          children: [
            AutoRoute(path: 'home', page: HomeRoute.page),
            AutoRoute(path: 'calendar', page: CalendarRoute.page),
            AutoRoute(path: 'follow-up', page: FollowUpRoute.page),
            AutoRoute(path: 'explore', page: ExploreRoute.page),
            AutoRoute(path: 'profile', page: ProfileRoute.page),
          ],
        ),
      ];
}
