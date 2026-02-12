import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:cycleapp/src/core/blocs/bottom_bar_navigation_bloc/bottom_bar_navigation_cubit.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/router/guards/guards.dart';
import 'package:cycleapp/src/core/router/router.dart';
import 'package:cycleapp/src/core/widgets/follow_up/cubit/follow_up_cubit.dart';
import 'package:cycleapp/src/data/repositories/blog_repository.dart';
import 'package:cycleapp/src/data/repositories/cycle_repository.dart';
import 'package:cycleapp/src/data/repositories/daily_log_repository.dart';
import 'package:cycleapp/src/data/repositories/prediction_repository.dart';
import 'package:cycleapp/src/data/repositories/user_repository.dart';
import 'package:cycleapp/src/core/blocs/blog_cubit/blog_cubit.dart';
import 'package:cycleapp/src/features/auth/data/repositories/auth_repository.dart';
import 'package:cycleapp/src/features/auth/data/repositories/email_link_storage.dart';
import 'package:cycleapp/src/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:cycleapp/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cycleapp/src/data/services/notification_service.dart';
import 'package:cycleapp/src/features/settings/settings_controller.dart';
import 'package:cycleapp/src/features/settings/settings_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // * External - Firebase
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // * Repositories
  sl.registerLazySingleton(() => EmailLinkStorage());
  sl.registerLazySingleton<IAuthRepository>(
    () => FirebaseAuthRepository(sl<FirebaseAuth>()),
  );
  sl.registerLazySingleton<IUserRepository>(
    () => FirestoreUserRepository(firestore: sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<ICycleRepository>(
    () => FirestoreCycleRepository(firestore: sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<IDailyLogRepository>(
    () => FirestoreDailyLogRepository(firestore: sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<IPredictionRepository>(
    () => FirestorePredictionRepository(firestore: sl<FirebaseFirestore>()),
  );
  sl.registerLazySingleton<IBlogRepository>(
    () => FirestoreBlogRepository(firestore: sl<FirebaseFirestore>()),
  );

  // * Cubits - Factory (new instance each time)
  sl.registerFactory(
    () => NavigationCubit(),
  );

  sl.registerFactory(
    () => FollowUpCubit(),
  );

  // * Cubits - Singleton (shared state)
  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      authRepository: sl<IAuthRepository>(),
      userRepository: sl<IUserRepository>(),
    ),
  );

  sl.registerLazySingleton<CycleCubit>(
    () => CycleCubit(
      cycleRepository: sl<ICycleRepository>(),
      dailyLogRepository: sl<IDailyLogRepository>(),
      predictionRepository: sl<IPredictionRepository>(),
      userRepository: sl<IUserRepository>(),
    ),
  );

  sl.registerLazySingleton<BlogCubit>(
    () => BlogCubit(blogRepository: sl<IBlogRepository>()),
  );

  // * Router and Guards
  sl.registerLazySingleton(() => AppRouter());
  sl.registerLazySingleton(() => AuthGuard(sl<IAuthRepository>()));

  // * Services
  sl.registerLazySingleton(() => NotificationService());

  // * Settings
  sl.registerLazySingleton(() => SettingsService());
  sl.registerLazySingleton(() => SettingsController(sl()));
}
