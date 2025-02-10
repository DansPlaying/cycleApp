import 'package:get_it/get_it.dart';
import 'package:vitaloria/src/core/router/guards.dart';
import 'package:vitaloria/src/core/router/router.dart';
import 'package:vitaloria/src/features/settings/settings_controller.dart';
import 'package:vitaloria/src/features/settings/settings_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerLazySingleton(() => AppRouter());
  sl.registerLazySingleton(() => SettingsController(sl()));
  sl.registerLazySingleton(() => AuthGuard());
  sl.registerLazySingleton(() => SettingsService());

}
