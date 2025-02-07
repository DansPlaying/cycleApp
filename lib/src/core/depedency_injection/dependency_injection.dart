import 'package:get_it/get_it.dart';
import 'package:vitaloria/src/core/router/router.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerLazySingleton(() => AppRouter());
}
