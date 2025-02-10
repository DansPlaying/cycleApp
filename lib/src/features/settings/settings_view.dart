import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:vitaloria/src/core/depedency_injection/dependency_injection.dart';

import 'settings_controller.dart';

@RoutePage()
class SettingsViewScreen extends StatelessWidget {
  const SettingsViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = sl<SettingsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: DropdownButton<ThemeMode>(
          value: controller.themeMode,
          onChanged: controller.updateThemeMode,
          items: const [
            DropdownMenuItem(
              value: ThemeMode.system,
              child: Text('System Theme'),
            ),
            DropdownMenuItem(
              value: ThemeMode.light,
              child: Text('Light Theme'),
            ),
            DropdownMenuItem(
              value: ThemeMode.dark,
              child: Text('Dark Theme'),
            )
          ],
        ),
      ),
    );
  }
}
