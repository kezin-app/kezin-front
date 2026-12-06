// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_api/admin_api.dart' as _i35;
import 'package:admin_places/src/common/data/fakes/fake_place_catalog.dart'
    as _i545;
import 'package:admin_places/src/features/place_form/data/datasources/fake_place_form_remote_data_source.dart'
    as _i745;
import 'package:admin_places/src/features/place_form/data/datasources/fake_place_media_remote_data_source.dart'
    as _i142;
import 'package:admin_places/src/features/place_form/data/datasources/fake_place_reference_remote_data_source.dart'
    as _i301;
import 'package:admin_places/src/features/place_form/data/datasources/place_form_remote_data_source.dart'
    as _i919;
import 'package:admin_places/src/features/place_form/data/datasources/place_media_remote_data_source.dart'
    as _i845;
import 'package:admin_places/src/features/place_form/data/datasources/place_reference_remote_data_source.dart'
    as _i329;
import 'package:admin_places/src/features/place_form/data/repositories/place_form_repository_impl.dart'
    as _i765;
import 'package:admin_places/src/features/place_form/data/repositories/place_photo_repository_impl.dart'
    as _i424;
import 'package:admin_places/src/features/place_form/data/services/app_file_place_photo_picker.dart'
    as _i648;
import 'package:admin_places/src/features/place_form/data/services/unsupported_place_photo_drop_source.dart'
    as _i394;
import 'package:admin_places/src/features/place_form/domain/repositories/place_form_repository.dart'
    as _i899;
import 'package:admin_places/src/features/place_form/domain/repositories/place_photo_repository.dart'
    as _i607;
import 'package:admin_places/src/features/place_form/domain/services/place_photo_drop_source.dart'
    as _i1065;
import 'package:admin_places/src/features/place_form/domain/services/place_photo_picker.dart'
    as _i959;
import 'package:admin_places/src/features/place_form/domain/usecases/confirm_place_information_use_case.dart'
    as _i337;
import 'package:admin_places/src/features/place_form/domain/usecases/load_place_form_use_case.dart'
    as _i609;
import 'package:admin_places/src/features/place_form/domain/usecases/save_place_use_case.dart'
    as _i708;
import 'package:admin_places/src/features/place_form/domain/usecases/search_place_locations_use_case.dart'
    as _i298;
import 'package:admin_places/src/features/place_form/domain/usecases/upload_place_photo_use_case.dart'
    as _i164;
import 'package:admin_places/src/features/place_form/presentation/blocs/place_confirm/place_confirm_bloc.dart'
    as _i655;
import 'package:admin_places/src/features/place_form/presentation/blocs/place_form/place_form_bloc.dart'
    as _i813;
import 'package:admin_places/src/features/place_form/presentation/blocs/place_location_search/place_location_search_bloc.dart'
    as _i168;
import 'package:admin_places/src/features/place_form/presentation/blocs/place_photo_upload/place_photo_upload_bloc.dart'
    as _i629;
import 'package:admin_places/src/features/place_form/presentation/blocs/place_save/place_save_bloc.dart'
    as _i844;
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
import 'package:dio/dio.dart' as _i361;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

const String _fake = 'fake';
const String _real = 'real';

class AdminPlacesPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i545.FakePlaceCatalog>(() => _i545.FakePlaceCatalog());
    gh.lazySingleton<_i959.PlacePhotoPicker>(
      () => const _i648.AppFilePlacePhotoPicker(),
    );
    gh.lazySingleton<_i23.PlaceRemoteDataSource>(
      () => _i151.FakePlaceRemoteDataSource(gh<_i545.FakePlaceCatalog>()),
      registerFor: {_fake},
    );
    gh.singleton<_i845.PlaceMediaRemoteDataSource>(
      () => _i142.FakePlaceMediaRemoteDataSource(gh<_i545.FakePlaceCatalog>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i1065.PlacePhotoDropSource>(
      () => const _i394.UnsupportedPlacePhotoDropSource(),
    );
    gh.lazySingleton<_i919.PlaceFormRemoteDataSource>(
      () => _i745.FakePlaceFormRemoteDataSource(
        gh<_i545.FakePlaceCatalog>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i845.PlaceMediaRemoteDataSource>(
      () => _i845.PlaceMediaRemoteDataSourceImpl(
        gh<_i35.AdminApi>(),
        gh<_i361.Dio>(),
      ),
      registerFor: {_real},
    );
    gh.singleton<_i329.PlaceReferenceRemoteDataSource>(
      () => _i301.FakePlaceReferenceRemoteDataSource(),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i919.PlaceFormRemoteDataSource>(
      () => _i919.PlaceFormRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i329.PlaceReferenceRemoteDataSource>(
      () => _i329.PlaceReferenceRemoteDataSourceImpl(
        gh<_i361.Dio>(instanceName: 'adminApiDio'),
      ),
      registerFor: {_real},
    );
    gh.lazySingleton<_i23.PlaceRemoteDataSource>(
      () => _i23.PlaceRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i582.PlaceRepository>(
      () => _i134.PlaceRepositoryImpl(gh<_i23.PlaceRemoteDataSource>()),
    );
    gh.lazySingleton<_i607.PlacePhotoRepository>(
      () => _i424.PlacePhotoRepositoryImpl(
        gh<_i845.PlaceMediaRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i164.UploadPlacePhotoUseCase>(
      () => _i164.UploadPlacePhotoUseCase(
        gh<_i607.PlacePhotoRepository>(),
        gh<_i959.PlacePhotoPicker>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i899.PlaceFormRepository>(
      () => _i765.PlaceFormRepositoryImpl(
        gh<_i919.PlaceFormRemoteDataSource>(),
        gh<_i329.PlaceReferenceRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i337.ConfirmPlaceInformationUseCase>(
      () => _i337.ConfirmPlaceInformationUseCase(
        gh<_i899.PlaceFormRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i609.LoadPlaceFormUseCase>(
      () => _i609.LoadPlaceFormUseCase(
        gh<_i899.PlaceFormRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i708.SavePlaceUseCase>(
      () => _i708.SavePlaceUseCase(
        gh<_i899.PlaceFormRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i655.PlaceConfirmBloc>(
      () => _i655.PlaceConfirmBloc(gh<_i337.ConfirmPlaceInformationUseCase>()),
    );
    gh.factory<_i813.PlaceFormBloc>(
      () => _i813.PlaceFormBloc(gh<_i609.LoadPlaceFormUseCase>()),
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
    gh.factory<_i629.PlacePhotoUploadBloc>(
      () => _i629.PlacePhotoUploadBloc(gh<_i164.UploadPlacePhotoUseCase>()),
    );
    gh.lazySingleton<_i298.SearchPlaceLocationsUseCase>(
      () => _i298.SearchPlaceLocationsUseCase(gh<_i899.PlaceFormRepository>()),
    );
    gh.factory<_i417.PlacesBloc>(
      () => _i417.PlacesBloc(gh<_i237.ListPlacesUseCase>()),
    );
    gh.factory<_i844.PlaceSaveBloc>(
      () => _i844.PlaceSaveBloc(gh<_i708.SavePlaceUseCase>()),
    );
    gh.factory<_i699.PlaceStateChangeBloc>(
      () => _i699.PlaceStateChangeBloc(gh<_i477.ChangePlaceStateUseCase>()),
    );
    gh.factory<_i168.PlaceLocationSearchBloc>(
      () => _i168.PlaceLocationSearchBloc(
        gh<_i298.SearchPlaceLocationsUseCase>(),
      ),
    );
  }
}
