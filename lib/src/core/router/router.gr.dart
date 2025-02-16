// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i10;
import 'package:flutter/material.dart' as _i11;
import 'package:vitaloria/src/core/router/authenticated_router.dart' as _i1;
import 'package:vitaloria/src/core/screens/calendar/calendar_page.dart' as _i2;
import 'package:vitaloria/src/core/screens/explore/explore_page.dart' as _i3;
import 'package:vitaloria/src/core/screens/follow_up/follow_up_page.dart'
    as _i4;
import 'package:vitaloria/src/core/screens/home/home.dart' as _i5;
import 'package:vitaloria/src/core/screens/main/main_page.dart' as _i6;
import 'package:vitaloria/src/core/screens/profile/profile_page.dart' as _i7;
import 'package:vitaloria/src/features/sample_feature/sample_item.dart' as _i12;
import 'package:vitaloria/src/features/sample_feature/sample_item_list_view.dart'
    as _i8;
import 'package:vitaloria/src/features/settings/settings_view.dart' as _i9;

/// generated route for
/// [_i1.AuthenticatedRouterPage]
class AuthenticatedRouterRoute extends _i10.PageRouteInfo<void> {
  const AuthenticatedRouterRoute({List<_i10.PageRouteInfo>? children})
    : super(AuthenticatedRouterRoute.name, initialChildren: children);

  static const String name = 'AuthenticatedRouterRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i1.AuthenticatedRouterPage();
    },
  );
}

/// generated route for
/// [_i2.CalendarScreen]
class CalendarRoute extends _i10.PageRouteInfo<void> {
  const CalendarRoute({List<_i10.PageRouteInfo>? children})
    : super(CalendarRoute.name, initialChildren: children);

  static const String name = 'CalendarRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i2.CalendarScreen();
    },
  );
}

/// generated route for
/// [_i3.ExploreScreen]
class ExploreRoute extends _i10.PageRouteInfo<void> {
  const ExploreRoute({List<_i10.PageRouteInfo>? children})
    : super(ExploreRoute.name, initialChildren: children);

  static const String name = 'ExploreRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i3.ExploreScreen();
    },
  );
}

/// generated route for
/// [_i4.FollowUpScreen]
class FollowUpRoute extends _i10.PageRouteInfo<void> {
  const FollowUpRoute({List<_i10.PageRouteInfo>? children})
    : super(FollowUpRoute.name, initialChildren: children);

  static const String name = 'FollowUpRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i4.FollowUpScreen();
    },
  );
}

/// generated route for
/// [_i5.HomeScreen]
class HomeRoute extends _i10.PageRouteInfo<void> {
  const HomeRoute({List<_i10.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i5.HomeScreen();
    },
  );
}

/// generated route for
/// [_i6.MainScreen]
class MainRoute extends _i10.PageRouteInfo<void> {
  const MainRoute({List<_i10.PageRouteInfo>? children})
    : super(MainRoute.name, initialChildren: children);

  static const String name = 'MainRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i6.MainScreen();
    },
  );
}

/// generated route for
/// [_i7.ProfileScreen]
class ProfileRoute extends _i10.PageRouteInfo<void> {
  const ProfileRoute({List<_i10.PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i7.ProfileScreen();
    },
  );
}

/// generated route for
/// [_i8.SampleItemListViewScreen]
class SampleItemListViewRoute
    extends _i10.PageRouteInfo<SampleItemListViewRouteArgs> {
  SampleItemListViewRoute({
    _i11.Key? key,
    List<_i12.SampleItem> items = const [],
    List<_i10.PageRouteInfo>? children,
  }) : super(
         SampleItemListViewRoute.name,
         args: SampleItemListViewRouteArgs(key: key, items: items),
         initialChildren: children,
       );

  static const String name = 'SampleItemListViewRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SampleItemListViewRouteArgs>(
        orElse: () => const SampleItemListViewRouteArgs(),
      );
      return _i8.SampleItemListViewScreen(key: args.key, items: args.items);
    },
  );
}

class SampleItemListViewRouteArgs {
  const SampleItemListViewRouteArgs({this.key, this.items = const []});

  final _i11.Key? key;

  final List<_i12.SampleItem> items;

  @override
  String toString() {
    return 'SampleItemListViewRouteArgs{key: $key, items: $items}';
  }
}

/// generated route for
/// [_i9.SettingsViewScreen]
class SettingsViewRoute extends _i10.PageRouteInfo<void> {
  const SettingsViewRoute({List<_i10.PageRouteInfo>? children})
    : super(SettingsViewRoute.name, initialChildren: children);

  static const String name = 'SettingsViewRoute';

  static _i10.PageInfo page = _i10.PageInfo(
    name,
    builder: (data) {
      return const _i9.SettingsViewScreen();
    },
  );
}
