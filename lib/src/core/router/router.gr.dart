// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i15;
import 'package:collection/collection.dart' as _i18;
import 'package:cycleapp/src/core/router/authenticated_router.dart' as _i1;
import 'package:cycleapp/src/core/screens/calendar/calendar_page.dart' as _i2;
import 'package:cycleapp/src/core/screens/explore/explore_page.dart' as _i3;
import 'package:cycleapp/src/core/screens/follow_up/follow_up_page.dart' as _i4;
import 'package:cycleapp/src/core/screens/home/home.dart' as _i6;
import 'package:cycleapp/src/core/screens/main/main_page.dart' as _i8;
import 'package:cycleapp/src/core/screens/profile/profile_page.dart' as _i10;
import 'package:cycleapp/src/features/auth/presentation/screens/forgot_password_screen.dart'
    as _i5;
import 'package:cycleapp/src/features/auth/presentation/screens/login_screen.dart'
    as _i7;
import 'package:cycleapp/src/features/auth/presentation/screens/onboarding_screen.dart'
    as _i9;
import 'package:cycleapp/src/features/auth/presentation/screens/signup_screen.dart'
    as _i13;
import 'package:cycleapp/src/features/auth/presentation/screens/splash_screen.dart'
    as _i14;
import 'package:cycleapp/src/features/sample_feature/sample_item.dart' as _i17;
import 'package:cycleapp/src/features/sample_feature/sample_item_list_view.dart'
    as _i11;
import 'package:cycleapp/src/features/settings/settings_view.dart' as _i12;
import 'package:flutter/material.dart' as _i16;

/// generated route for
/// [_i1.AuthenticatedRouterPage]
class AuthenticatedRouterRoute extends _i15.PageRouteInfo<void> {
  const AuthenticatedRouterRoute({List<_i15.PageRouteInfo>? children})
      : super(AuthenticatedRouterRoute.name, initialChildren: children);

  static const String name = 'AuthenticatedRouterRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i1.AuthenticatedRouterPage();
    },
  );
}

/// generated route for
/// [_i2.CalendarScreen]
class CalendarRoute extends _i15.PageRouteInfo<void> {
  const CalendarRoute({List<_i15.PageRouteInfo>? children})
      : super(CalendarRoute.name, initialChildren: children);

  static const String name = 'CalendarRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i2.CalendarScreen();
    },
  );
}

/// generated route for
/// [_i3.ExploreScreen]
class ExploreRoute extends _i15.PageRouteInfo<void> {
  const ExploreRoute({List<_i15.PageRouteInfo>? children})
      : super(ExploreRoute.name, initialChildren: children);

  static const String name = 'ExploreRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i3.ExploreScreen();
    },
  );
}

/// generated route for
/// [_i4.FollowUpScreen]
class FollowUpRoute extends _i15.PageRouteInfo<void> {
  const FollowUpRoute({List<_i15.PageRouteInfo>? children})
      : super(FollowUpRoute.name, initialChildren: children);

  static const String name = 'FollowUpRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i4.FollowUpScreen();
    },
  );
}

/// generated route for
/// [_i5.ForgotPasswordScreen]
class ForgotPasswordRoute extends _i15.PageRouteInfo<void> {
  const ForgotPasswordRoute({List<_i15.PageRouteInfo>? children})
      : super(ForgotPasswordRoute.name, initialChildren: children);

  static const String name = 'ForgotPasswordRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i5.ForgotPasswordScreen();
    },
  );
}

/// generated route for
/// [_i6.HomeScreen]
class HomeRoute extends _i15.PageRouteInfo<void> {
  const HomeRoute({List<_i15.PageRouteInfo>? children})
      : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i6.HomeScreen();
    },
  );
}

/// generated route for
/// [_i7.LoginScreen]
class LoginRoute extends _i15.PageRouteInfo<void> {
  const LoginRoute({List<_i15.PageRouteInfo>? children})
      : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i7.LoginScreen();
    },
  );
}

/// generated route for
/// [_i8.MainScreen]
class MainRoute extends _i15.PageRouteInfo<void> {
  const MainRoute({List<_i15.PageRouteInfo>? children})
      : super(MainRoute.name, initialChildren: children);

  static const String name = 'MainRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i8.MainScreen();
    },
  );
}

/// generated route for
/// [_i9.OnboardingScreen]
class OnboardingRoute extends _i15.PageRouteInfo<void> {
  const OnboardingRoute({List<_i15.PageRouteInfo>? children})
      : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i9.OnboardingScreen();
    },
  );
}

/// generated route for
/// [_i10.ProfileScreen]
class ProfileRoute extends _i15.PageRouteInfo<void> {
  const ProfileRoute({List<_i15.PageRouteInfo>? children})
      : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i10.ProfileScreen();
    },
  );
}

/// generated route for
/// [_i11.SampleItemListViewScreen]
class SampleItemListViewRoute
    extends _i15.PageRouteInfo<SampleItemListViewRouteArgs> {
  SampleItemListViewRoute({
    _i16.Key? key,
    List<_i17.SampleItem> items = const [],
    List<_i15.PageRouteInfo>? children,
  }) : super(
          SampleItemListViewRoute.name,
          args: SampleItemListViewRouteArgs(key: key, items: items),
          initialChildren: children,
        );

  static const String name = 'SampleItemListViewRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SampleItemListViewRouteArgs>(
        orElse: () => const SampleItemListViewRouteArgs(),
      );
      return _i11.SampleItemListViewScreen(key: args.key, items: args.items);
    },
  );
}

class SampleItemListViewRouteArgs {
  const SampleItemListViewRouteArgs({this.key, this.items = const []});

  final _i16.Key? key;

  final List<_i17.SampleItem> items;

  @override
  String toString() {
    return 'SampleItemListViewRouteArgs{key: $key, items: $items}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SampleItemListViewRouteArgs) return false;
    return key == other.key &&
        const _i18.ListEquality<_i17.SampleItem>().equals(items, other.items);
  }

  @override
  int get hashCode =>
      key.hashCode ^ const _i18.ListEquality<_i17.SampleItem>().hash(items);
}

/// generated route for
/// [_i12.SettingsViewScreen]
class SettingsViewRoute extends _i15.PageRouteInfo<void> {
  const SettingsViewRoute({List<_i15.PageRouteInfo>? children})
      : super(SettingsViewRoute.name, initialChildren: children);

  static const String name = 'SettingsViewRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i12.SettingsViewScreen();
    },
  );
}

/// generated route for
/// [_i13.SignupScreen]
class SignupRoute extends _i15.PageRouteInfo<void> {
  const SignupRoute({List<_i15.PageRouteInfo>? children})
      : super(SignupRoute.name, initialChildren: children);

  static const String name = 'SignupRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i13.SignupScreen();
    },
  );
}

/// generated route for
/// [_i14.SplashScreen]
class SplashRoute extends _i15.PageRouteInfo<void> {
  const SplashRoute({List<_i15.PageRouteInfo>? children})
      : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i14.SplashScreen();
    },
  );
}
