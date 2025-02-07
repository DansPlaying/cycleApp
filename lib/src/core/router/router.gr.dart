// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i3;
import 'package:flutter/material.dart' as _i4;
import 'package:vitaloria/src/features/sample_feature/sample_item.dart' as _i5;
import 'package:vitaloria/src/features/sample_feature/sample_item_list_view.dart'
    as _i1;
import 'package:vitaloria/src/features/settings/settings_controller.dart'
    as _i6;
import 'package:vitaloria/src/features/settings/settings_view.dart' as _i2;

/// generated route for
/// [_i1.SampleItemListView]
class SampleItemListView extends _i3.PageRouteInfo<SampleItemListViewArgs> {
  SampleItemListView({
    _i4.Key? key,
    List<_i5.SampleItem> items = const [],
    List<_i3.PageRouteInfo>? children,
  }) : super(
         SampleItemListView.name,
         args: SampleItemListViewArgs(key: key, items: items),
         initialChildren: children,
       );

  static const String name = 'SampleItemListView';

  static _i3.PageInfo page = _i3.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SampleItemListViewArgs>(
        orElse: () => const SampleItemListViewArgs(),
      );
      return _i1.SampleItemListView(key: args.key, items: args.items);
    },
  );
}

class SampleItemListViewArgs {
  const SampleItemListViewArgs({this.key, this.items = const []});

  final _i4.Key? key;

  final List<_i5.SampleItem> items;

  @override
  String toString() {
    return 'SampleItemListViewArgs{key: $key, items: $items}';
  }
}

/// generated route for
/// [_i2.SettingsView]
class SettingsView extends _i3.PageRouteInfo<SettingsViewArgs> {
  SettingsView({
    _i4.Key? key,
    required _i6.SettingsController controller,
    List<_i3.PageRouteInfo>? children,
  }) : super(
         SettingsView.name,
         args: SettingsViewArgs(key: key, controller: controller),
         initialChildren: children,
       );

  static const String name = 'SettingsView';

  static _i3.PageInfo page = _i3.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SettingsViewArgs>();
      return _i2.SettingsView(key: args.key, controller: args.controller);
    },
  );
}

class SettingsViewArgs {
  const SettingsViewArgs({this.key, required this.controller});

  final _i4.Key? key;

  final _i6.SettingsController controller;

  @override
  String toString() {
    return 'SettingsViewArgs{key: $key, controller: $controller}';
  }
}
