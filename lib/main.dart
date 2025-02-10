import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:vitaloria/firebase_options.dart';

import 'src/app.dart';
import 'src/features/settings/settings_controller.dart';
import 'src/features/settings/settings_service.dart';
import 'src/core/depedency_injection/dependency_injection.dart' as di;


void main() async {
  await di.init();
  final settingsController = SettingsController(SettingsService());
  
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await settingsController.loadSettings();
  runApp(
    MyApp(settingsController: settingsController)
  );
}
