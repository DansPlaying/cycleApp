// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i4;
import 'package:flutter/material.dart' as _i5;
import 'package:vitaloria/src/core/screens/home/home.dart' as _i1;
import 'package:vitaloria/src/features/sample_feature/sample_item.dart' as _i6;
import 'package:vitaloria/src/features/sample_feature/sample_item_list_view.dart'
    as _i2;
import 'package:vitaloria/src/features/settings/settings_view.dart' as _i3;

/// generated route for
/// [_i1.HomeScreen]
class HomeRoute extends _i4.PageRouteInfo<void> {
  const HomeRoute({List<_i4.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i4.PageInfo page = _i4.PageInfo(
    name,
    builder: (data) {
      return const _i1.HomeScreen();
    },
  );
}

/// generated route for
/// [_i2.SampleItemListViewScreen]
class SampleItemListViewRoute
    extends _i4.PageRouteInfo<SampleItemListViewRouteArgs> {
  SampleItemListViewRoute({
    _i5.Key? key,
    List<_i6.SampleItem> items = const [],
    List<_i4.PageRouteInfo>? children,
  }) : super(
         SampleItemListViewRoute.name,
         args: SampleItemListViewRouteArgs(key: key, items: items),
         initialChildren: children,
       );

  static const String name = 'SampleItemListViewRoute';

  static _i4.PageInfo page = _i4.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SampleItemListViewRouteArgs>(
        orElse: () => const SampleItemListViewRouteArgs(),
      );
      return _i2.SampleItemListViewScreen(key: args.key, items: args.items);
    },
  );
}

class SampleItemListViewRouteArgs {
  const SampleItemListViewRouteArgs({this.key, this.items = const []});

  final _i5.Key? key;

  final List<_i6.SampleItem> items;

  @override
  String toString() {
    return 'SampleItemListViewRouteArgs{key: $key, items: $items}';
  }
}

/// generated route for
/// [_i3.SettingsViewScreen]
class SettingsViewRoute extends _i4.PageRouteInfo<void> {
  const SettingsViewRoute({List<_i4.PageRouteInfo>? children})
    : super(SettingsViewRoute.name, initialChildren: children);

  static const String name = 'SettingsViewRoute';

  static _i4.PageInfo page = _i4.PageInfo(
    name,
    builder: (data) {
      return const _i3.SettingsViewScreen();
    },
  );
}
