import 'package:auto_route/auto_route.dart';
import 'package:vitaloria/src/core/router/guards.dart';
import 'package:vitaloria/src/core/router/router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => const RouteType.material();

  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          path: "/",
          guards: [AuthGuard()],
          page: SampleItemListViewRoute.page,
          children: []
          ),
            AutoRoute(
              page: SettingsViewRoute.page
            ),
            AutoRoute(
              page: HomeRoute.page
            ),
      ];
}
