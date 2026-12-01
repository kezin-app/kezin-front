// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_places/src/common/data/fakes/fake_place_catalog.dart'
    as _i545;
import 'package:admin_places/src/features/places/data/datasources/fake_place_remote_data_source.dart'
    as _i151;
import 'package:admin_places/src/features/places/data/datasources/place_remote_data_source.dart'
    as _i23;
import 'package:admin_places/src/features/places/data/repositories/place_repository_impl.dart'
    as _i134;
import 'package:admin_places/src/features/places/domain/repositories/place_repository.dart'
    as _i582;
import 'package:admin_places/src/features/places/domain/usecases/change_place_state_use_case.dart'
    as _i477;
import 'package:admin_places/src/features/places/domain/usecases/list_places_use_case.dart'
    as _i237;
import 'package:admin_places/src/features/places/presentation/blocs/place_state_change/place_state_change_bloc.dart'
    as _i699;
import 'package:admin_places/src/features/places/presentation/blocs/places/places_bloc.dart'
    as _i417;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

class AdminPlacesPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i545.FakePlaceCatalog>(() => _i545.FakePlaceCatalog());
    gh.singleton<_i23.PlaceRemoteDataSource>(
      () => _i151.FakePlaceRemoteDataSource(gh<_i545.FakePlaceCatalog>()),
    );
    gh.lazySingleton<_i582.PlaceRepository>(
      () => _i134.PlaceRepositoryImpl(gh<_i23.PlaceRemoteDataSource>()),
    );
    gh.lazySingleton<_i477.ChangePlaceStateUseCase>(
      () => _i477.ChangePlaceStateUseCase(
        gh<_i582.PlaceRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i237.ListPlacesUseCase>(
      () => _i237.ListPlacesUseCase(
        gh<_i582.PlaceRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i699.PlaceStateChangeBloc>(
      () => _i699.PlaceStateChangeBloc(gh<_i477.ChangePlaceStateUseCase>()),
    );
    gh.factory<_i417.PlacesBloc>(
      () => _i417.PlacesBloc(gh<_i237.ListPlacesUseCase>()),
    );
  }
}
