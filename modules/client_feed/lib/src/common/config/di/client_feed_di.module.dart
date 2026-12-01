// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_feed/src/common/feed_mode/data/api/kezin_feed_mode_api.dart'
    as _i276;
import 'package:client_feed/src/common/feed_mode/data/datasources/feed_mode_remote_data_source.dart'
    as _i967;
import 'package:client_feed/src/common/feed_mode/data/di/feed_mode_api_module.dart'
    as _i456;
import 'package:client_feed/src/common/feed_mode/data/repositories/feed_mode_repository_impl.dart'
    as _i127;
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart'
    as _i51;
import 'package:client_feed/src/common/feed_mode/domain/usecases/load_feed_mode_use_case.dart'
    as _i62;
import 'package:client_feed/src/common/feed_mode/domain/usecases/set_feed_mode_use_case.dart'
    as _i928;
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart'
    as _i740;
import 'package:client_feed/src/common/location/data/api/kezin_catalog_districts_api.dart'
    as _i835;
import 'package:client_feed/src/common/location/data/datasources/districts_remote_data_source.dart'
    as _i778;
import 'package:client_feed/src/common/location/data/di/districts_api_module.dart'
    as _i207;
import 'package:client_feed/src/common/location/data/repositories/device_location_repository_impl.dart'
    as _i309;
import 'package:client_feed/src/common/location/data/repositories/districts_repository_impl.dart'
    as _i939;
import 'package:client_feed/src/common/location/data/repositories/near_you_preferences_repository_impl.dart'
    as _i559;
import 'package:client_feed/src/common/location/data/services/location_platform.dart'
    as _i1048;
import 'package:client_feed/src/common/location/domain/repositories/device_location_repository.dart'
    as _i416;
import 'package:client_feed/src/common/location/domain/repositories/districts_repository.dart'
    as _i216;
import 'package:client_feed/src/common/location/domain/repositories/near_you_preferences_repository.dart'
    as _i821;
import 'package:client_feed/src/common/location/domain/usecases/accept_near_you_explanation_use_case.dart'
    as _i962;
import 'package:client_feed/src/common/location/domain/usecases/list_near_you_districts_use_case.dart'
    as _i816;
import 'package:client_feed/src/common/location/domain/usecases/open_location_settings_use_case.dart'
    as _i516;
import 'package:client_feed/src/common/location/domain/usecases/read_near_you_district_use_case.dart'
    as _i647;
import 'package:client_feed/src/common/location/domain/usecases/resolve_near_you_use_case.dart'
    as _i764;
import 'package:client_feed/src/common/location/domain/usecases/save_near_you_district_use_case.dart'
    as _i855;
import 'package:client_feed/src/common/location/presentation/blocs/district_picker/district_picker_bloc.dart'
    as _i310;
import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart'
    as _i927;
import 'package:client_feed/src/features/feed/data/api/kezin_feed_api.dart'
    as _i575;
import 'package:client_feed/src/features/feed/data/datasources/feed_remote_data_source.dart'
    as _i680;
import 'package:client_feed/src/features/feed/data/di/feed_api_module.dart'
    as _i269;
import 'package:client_feed/src/features/feed/data/repositories/feed_repository_impl.dart'
    as _i587;
import 'package:client_feed/src/features/feed/domain/repositories/feed_repository.dart'
    as _i73;
import 'package:client_feed/src/features/feed/domain/usecases/load_feed_use_case.dart'
    as _i774;
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart'
    as _i656;
import 'package:client_feed/src/features/onboarding/domain/usecases/finish_onboarding_use_case.dart'
    as _i70;
import 'package:client_feed/src/features/onboarding/domain/usecases/load_onboarding_use_case.dart'
    as _i317;
import 'package:client_feed/src/features/onboarding/domain/usecases/should_show_onboarding_use_case.dart'
    as _i206;
import 'package:client_feed/src/features/onboarding/presentation/blocs/onboarding/onboarding_bloc.dart'
    as _i346;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientFeedPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final districtsApiModule = _$DistrictsApiModule();
    final feedModeApiModule = _$FeedModeApiModule();
    final feedApiModule = _$FeedApiModule();
    gh.lazySingleton<_i821.NearYouPreferencesRepository>(
      () => _i559.NearYouPreferencesRepositoryImpl(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i1048.LocationPlatform>(
      () => const _i1048.GeolocatorLocationPlatform(),
    );
    gh.lazySingleton<_i835.KezinCatalogDistrictsApi>(
      () => districtsApiModule.districtsApi(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.lazySingleton<_i276.KezinFeedModeApi>(
      () => feedModeApiModule.feedModeApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i575.KezinFeedApi>(
      () => feedApiModule.feedApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i317.LoadOnboardingUseCase>(
      () => _i317.LoadOnboardingUseCase(
        gh<_i811.CatalogRepository>(),
        gh<_i811.GuestChoicesStore>(),
      ),
    );
    gh.lazySingleton<_i70.FinishOnboardingUseCase>(
      () => _i70.FinishOnboardingUseCase(gh<_i811.GuestChoicesStore>()),
    );
    gh.lazySingleton<_i206.ShouldShowOnboardingUseCase>(
      () => _i206.ShouldShowOnboardingUseCase(gh<_i811.GuestChoicesStore>()),
    );
    gh.lazySingleton<_i647.ReadNearYouDistrictUseCase>(
      () => _i647.ReadNearYouDistrictUseCase(
        gh<_i821.NearYouPreferencesRepository>(),
      ),
    );
    gh.lazySingleton<_i855.SaveNearYouDistrictUseCase>(
      () => _i855.SaveNearYouDistrictUseCase(
        gh<_i821.NearYouPreferencesRepository>(),
      ),
    );
    gh.factory<_i346.OnboardingBloc>(
      () => _i346.OnboardingBloc(
        gh<_i317.LoadOnboardingUseCase>(),
        gh<_i70.FinishOnboardingUseCase>(),
      ),
    );
    gh.singleton<_i967.FeedModeRemoteDataSource>(
      () => _i967.FeedModeRemoteDataSourceImpl(gh<_i276.KezinFeedModeApi>()),
    );
    gh.singleton<_i680.FeedRemoteDataSource>(
      () => _i680.FeedRemoteDataSourceImpl(gh<_i575.KezinFeedApi>()),
    );
    gh.lazySingleton<_i416.DeviceLocationRepository>(
      () => _i309.DeviceLocationRepositoryImpl(gh<_i1048.LocationPlatform>()),
    );
    gh.singleton<_i778.DistrictsRemoteDataSource>(
      () => _i778.DistrictsRemoteDataSourceImpl(
        gh<_i835.KezinCatalogDistrictsApi>(),
      ),
    );
    gh.lazySingleton<_i962.AcceptNearYouExplanationUseCase>(
      () => _i962.AcceptNearYouExplanationUseCase(
        gh<_i416.DeviceLocationRepository>(),
        gh<_i821.NearYouPreferencesRepository>(),
      ),
    );
    gh.lazySingleton<_i764.ResolveNearYouUseCase>(
      () => _i764.ResolveNearYouUseCase(
        gh<_i416.DeviceLocationRepository>(),
        gh<_i821.NearYouPreferencesRepository>(),
      ),
    );
    gh.lazySingleton<_i516.OpenLocationSettingsUseCase>(
      () => _i516.OpenLocationSettingsUseCase(
        gh<_i416.DeviceLocationRepository>(),
      ),
    );
    gh.singleton<_i73.FeedRepository>(
      () => _i587.FeedRepositoryImpl(
        gh<_i680.FeedRemoteDataSource>(),
        gh<_i494.LocalStorage>(),
      ),
    );
    gh.singleton<_i51.FeedModeRepository>(
      () => _i127.FeedModeRepositoryImpl(
        gh<_i967.FeedModeRemoteDataSource>(),
        gh<_i494.LocalStorage>(),
      ),
    );
    gh.factory<_i927.NearYouBloc>(
      () => _i927.NearYouBloc(
        gh<_i764.ResolveNearYouUseCase>(),
        gh<_i962.AcceptNearYouExplanationUseCase>(),
        gh<_i647.ReadNearYouDistrictUseCase>(),
        gh<_i855.SaveNearYouDistrictUseCase>(),
        gh<_i516.OpenLocationSettingsUseCase>(),
      ),
    );
    gh.lazySingleton<_i928.SetFeedModeUseCase>(
      () => _i928.SetFeedModeUseCase(
        gh<_i51.FeedModeRepository>(),
        gh<_i494.TokenStorage>(),
      ),
    );
    gh.singleton<_i216.DistrictsRepository>(
      () =>
          _i939.DistrictsRepositoryImpl(gh<_i778.DistrictsRemoteDataSource>()),
    );
    gh.lazySingleton<_i774.LoadFeedUseCase>(
      () => _i774.LoadFeedUseCase(
        gh<_i73.FeedRepository>(),
        gh<_i494.TokenStorage>(),
        gh<_i811.GuestChoicesStore>(),
        gh<_i51.FeedModeRepository>(),
      ),
    );
    gh.lazySingleton<_i816.ListNearYouDistrictsUseCase>(
      () => _i816.ListNearYouDistrictsUseCase(gh<_i216.DistrictsRepository>()),
    );
    gh.lazySingleton<_i62.LoadFeedModeUseCase>(
      () => _i62.LoadFeedModeUseCase(
        gh<_i51.FeedModeRepository>(),
        gh<_i494.TokenStorage>(),
      ),
    );
    gh.factory<_i656.FeedBloc>(
      () => _i656.FeedBloc(gh<_i774.LoadFeedUseCase>()),
    );
    gh.factory<_i740.FeedModeBloc>(
      () => _i740.FeedModeBloc(
        gh<_i62.LoadFeedModeUseCase>(),
        gh<_i928.SetFeedModeUseCase>(),
      ),
    );
    gh.factory<_i310.DistrictPickerBloc>(
      () => _i310.DistrictPickerBloc(gh<_i816.ListNearYouDistrictsUseCase>()),
    );
  }
}

class _$DistrictsApiModule extends _i207.DistrictsApiModule {}

class _$FeedModeApiModule extends _i456.FeedModeApiModule {}

class _$FeedApiModule extends _i269.FeedApiModule {}
