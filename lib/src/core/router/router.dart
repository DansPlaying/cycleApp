import 'package:auto_route/auto_route.dart';
import 'package:vitaloria/src/core/router/guards/guards.dart';
import 'package:vitaloria/src/core/router/router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => const RouteType.material();

  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          path: '/',
          page: MainRoute.page,
          initial: true,
          children: [
            AutoRoute(path: 'home', page: HomeRoute.page),
            AutoRoute(path: 'calendar', page: CalendarRoute.page),
            AutoRoute(path: 'follow-up', page: FollowUpRoute.page),
            AutoRoute(path: 'explore', page: ExploreRoute.page),
            AutoRoute(path: 'profile', page: ProfileRoute.page),
          ],
        ),

        // AutoRoute(
        //   path: "/",
        //   // guards: [AuthGuard()],
        //   page: AuthenticatedRouterRoute.page,
        //   children: [
        //     RedirectRoute(path: '', redirectTo: 'main'),

        //     AutoRoute(path: 'settings', page: SettingsViewRoute.page),
        //   ],
        // ),
      ];
}
