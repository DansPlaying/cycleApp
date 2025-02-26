import 'package:get_it/get_it.dart';
import 'package:vitaloria/src/core/blocs/bottom_bar_navigation_bloc/bottom_bar_navigation_cubit.dart';
import 'package:vitaloria/src/core/router/guards/guards.dart';
import 'package:vitaloria/src/core/router/router.dart';
import 'package:vitaloria/src/core/widgets/follow_up/cubit/follow_up_cubit.dart';
import 'package:vitaloria/src/features/settings/settings_controller.dart';
import 'package:vitaloria/src/features/settings/settings_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // * core
  sl.registerFactory(
    () => NavigationCubit(),
  );

  sl.registerFactory(
    () => FollowUpCubit(),
  );
  

  // * External

  sl.registerLazySingleton(() => AppRouter());
  sl.registerLazySingleton(() => SettingsController(sl()));
  sl.registerLazySingleton(() => AuthGuard());
  sl.registerLazySingleton(() => SettingsService());

}
