import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:vitaloria/src/core/router/router.gr.dart';

import 'sample_item.dart';

@RoutePage()
class SampleItemListViewScreen extends StatelessWidget {
  const SampleItemListViewScreen({
    super.key,
    this.items = const [],
  });

  final List<SampleItem> items;

  @override
  Widget build(BuildContext context) {
    AutoRouter.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sample Items TEST'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              // Navigate to the settings page. If the user leaves and returns
              // to the app after it has been killed while running in the
              // background, the navigation stack is restored.
              await context.router.push(HomeRoute());
            },
          ),
        ],
      ),

      // To work with lists that may contain a large number of items, it’s best
      // to use the ListView.builder constructor.
      //
      // In contrast to the default ListView constructor, which requires
      // building all Widgets up front, the ListView.builder constructor lazily
      // builds Widgets as they’re scrolled into view.
      body: ListView.builder(
        // Providing a restorationId allows the ListView to restore the
        // scroll position when a user leaves and returns to the app after it
        // has been killed while running in the background.
        itemCount: items.length,
        itemBuilder: (BuildContext context, int index) {
          final item = items[index];

          return ListTile(
              title: Text('SampleItem ${item.id}'),
              leading: const CircleAvatar(
                // Display the Flutter Logo image asset.
                foregroundImage: AssetImage('assets/images/flutter_logo.png'),
              ),
              onTap: () async {
                // Navigate to the details page. If the user leaves and returns to
                // the app after it has been killed while running in the
                // background, the navigation stack is restored.
                await context.router.push(SettingsViewRoute());
              });
        },
      ),
    );
  }
}
