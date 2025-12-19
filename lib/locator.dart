
import 'package:get_it/get_it.dart';

import 'repository/user_repository.dart';
import 'services/bildirim_gonderme_servis.dart';
import 'services/firebase_auth_service.dart';
import 'services/firebase_storage_service.dart';
import 'services/firestore_db_service.dart';

/// Uygulama genelinde kullanılacak Service Locator
final GetIt locator = GetIt.instance;

void setupLocator() {
  /// ================================
  /// AUTH SERVICES
  /// ================================
  locator.registerLazySingleton<FirebaseAuthService>(
        () => FirebaseAuthService(),
  );



  /// ================================
  /// FIREBASE SERVICES
  /// ================================
  locator.registerLazySingleton<FirestoreDBService>(
        () => FirestoreDBService(),
  );

  locator.registerLazySingleton<FirebaseStorageService>(
        () => FirebaseStorageService(),
  );

  /// ================================
  /// REPOSITORY
  /// ================================
  locator.registerLazySingleton<UserRepository>(
        () => UserRepository(),
  );

  /// ================================
  /// NOTIFICATION SERVICE
  /// ================================
  locator.registerLazySingleton<BildirimGondermeServis>(
        () => BildirimGondermeServis(),
  );
}
