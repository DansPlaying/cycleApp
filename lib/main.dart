import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cycleapp/firebase_options.dart';
import 'package:cycleapp/src/data/services/notification_service.dart';

import 'src/app.dart';
import 'src/features/settings/settings_controller.dart';
import 'src/features/settings/settings_service.dart';
import 'src/core/depedency_injection/dependency_injection.dart' as di;


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Enable Firestore offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  await di.init();

  // Initialize notification service
  await NotificationService().initialize();

  final settingsController = SettingsController(SettingsService());

  await settingsController.loadSettings();
  runApp(
    MyApp(settingsController: settingsController)
  );
}
