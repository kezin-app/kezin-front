// The catalog contract lives in `shared`, the repository implementation too.
import 'package:client_test_support/src/shared/fake_catalog_remote_data_source.dart';
import 'package:core/core.dart' show LocalStorage;
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

export 'package:client_test_support/src/shared/fake_catalog_remote_data_source.dart';

/// Registers what the app registers outside the modules, on fakes: the
/// `CatalogRepository` (cities and categories) over
/// `FakeCatalogRemoteDataSource`. The guest choices store is registered
/// after the modules by [registerGuestChoicesStore].
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start.
/// Owned by the coordinator, not by a module worker.
Future<void> registerSharedFakes(GetIt sl) async {
  final catalog = FakeCatalogRemoteDataSource();
  sl
    ..registerSingleton<FakeCatalogRemoteDataSource>(catalog)
    ..registerLazySingleton<CatalogRepository>(
      () => CatalogRepositoryImpl(sl<FakeCatalogRemoteDataSource>()),
    );
}

/// The guest choices store of `apps/client_app/lib/di/guest_choices_module`:
/// the real store on the in-memory local storage.
void registerGuestChoicesStore(GetIt sl) {
  sl.registerLazySingleton<GuestChoicesStore>(
    () => LocalGuestChoicesStore(sl<LocalStorage>()),
  );
}
