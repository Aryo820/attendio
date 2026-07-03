import 'package:get_it/get_it.dart';

import 'core/network/dio_client.dart';
import 'core/storage/token_storage.dart';
import 'core/utils/location_helper.dart';
import 'data/repositories/absen_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/master_repository.dart';
import 'data/repositories/profile_repository.dart';

/// Service locator global.
final getIt = GetIt.instance;

/// Registrasi seluruh dependency. Panggil sekali di `main()`.
void setupLocator() {
  // Core
  getIt.registerLazySingleton<TokenStorage>(() => TokenStorage());
  getIt.registerLazySingleton<DioClient>(() => DioClient(getIt<TokenStorage>()));
  getIt.registerLazySingleton<LocationHelper>(() => LocationHelper());

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
      () => AuthRepository(getIt<DioClient>(), getIt<TokenStorage>()));
  getIt.registerLazySingleton<AbsenRepository>(
      () => AbsenRepository(getIt<DioClient>()));
  getIt.registerLazySingleton<ProfileRepository>(
      () => ProfileRepository(getIt<DioClient>()));
  getIt.registerLazySingleton<MasterRepository>(
      () => MasterRepository(getIt<DioClient>()));
}
