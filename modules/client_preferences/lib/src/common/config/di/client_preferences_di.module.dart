// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_preferences/src/common/domain/interface_language_sync.dart'
    as _i883;
import 'package:client_preferences/src/features/user_preferences/data/api/kezin_settings_api.dart'
    as _i932;
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_remote_data_source.dart'
    as _i897;
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_local_data_source.dart'
    as _i937;
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_remote_data_source.dart'
    as _i669;
import 'package:client_preferences/src/features/user_preferences/data/di/settings_api_module.dart'
    as _i906;
import 'package:client_preferences/src/features/user_preferences/data/interceptors/accept_language_headers_provider.dart'
    as _i176;
import 'package:client_preferences/src/features/user_preferences/data/repositories/settings_marketing_consent_store.dart'
    as _i422;
import 'package:client_preferences/src/features/user_preferences/data/repositories/settings_repository_impl.dart'
    as _i690;
import 'package:client_preferences/src/features/user_preferences/data/repositories/user_preferences_repository_impl.dart'
    as _i233;
import 'package:client_preferences/src/features/user_preferences/data/services/interface_language_sync_impl.dart'
    as _i433;
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart'
    as _i762;
import 'package:client_preferences/src/features/user_preferences/domain/repositories/user_preferences_repository.dart'
    as _i796;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_language_use_case.dart'
    as _i973;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_preferences_use_case.dart'
    as _i922;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_theme_use_case.dart'
    as _i434;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_settings_use_case.dart'
    as _i948;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_consent_use_case.dart'
    as _i225;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_feed_personalized_use_case.dart'
    as _i267;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_language_use_case.dart'
    as _i73;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_notifications_use_case.dart'
    as _i189;
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_theme_use_case.dart'
    as _i212;
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/locale/locale_bloc.dart'
    as _i1005;
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/notifications/notifications_bloc.dart'
    as _i8;
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart'
    as _i656;
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/theme/theme_bloc.dart'
    as _i86;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientPreferencesPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final settingsApiModule = _$SettingsApiModule();
    gh.singleton<_i937.UserPreferencesLocalDataSource>(
      () => _i937.UserPreferencesLocalDataSourceImpl(
        localStorage: gh<_i494.LocalStorage>(),
      ),
    );
    gh.singleton<_i669.UserPreferencesRemoteDataSource>(
      () => _i669.UserPreferencesRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i932.KezinSettingsApi>(
      () => settingsApiModule.settingsApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i176.AcceptLanguageHeadersProvider>(
      () => _i176.AcceptLanguageHeadersProvider(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i897.SettingsRemoteDataSource>(
      () => _i897.SettingsRemoteDataSourceImpl(gh<_i932.KezinSettingsApi>()),
    );
    gh.singleton<_i762.SettingsRepository>(
      () => _i690.SettingsRepositoryImpl(gh<_i897.SettingsRemoteDataSource>()),
    );
    gh.singleton<_i811.MarketingConsentStore>(
      () => _i422.SettingsMarketingConsentStore(gh<_i762.SettingsRepository>()),
    );
    gh.singleton<_i883.InterfaceLanguageSync>(
      () =>
          _i433.InterfaceLanguageSyncImpl(gh<_i897.SettingsRemoteDataSource>()),
    );
    gh.lazySingleton<_i948.LoadSettingsUseCase>(
      () => _i948.LoadSettingsUseCase(gh<_i762.SettingsRepository>()),
    );
    gh.lazySingleton<_i225.SetConsentUseCase>(
      () => _i225.SetConsentUseCase(gh<_i762.SettingsRepository>()),
    );
    gh.lazySingleton<_i267.SetFeedPersonalizedUseCase>(
      () => _i267.SetFeedPersonalizedUseCase(gh<_i762.SettingsRepository>()),
    );
    gh.factory<_i656.SettingsBloc>(
      () => _i656.SettingsBloc(
        gh<_i948.LoadSettingsUseCase>(),
        gh<_i267.SetFeedPersonalizedUseCase>(),
        gh<_i225.SetConsentUseCase>(),
      ),
    );
    gh.singleton<_i796.UserPreferencesRepository>(
      () => _i233.UserPreferencesRepositoryImpl(
        gh<_i937.UserPreferencesLocalDataSource>(),
        gh<_i669.UserPreferencesRemoteDataSource>(),
        gh<_i883.InterfaceLanguageSync>(),
      ),
    );
    gh.lazySingleton<_i973.GetUserLanguageUseCase>(
      () => _i973.GetUserLanguageUseCase(gh<_i796.UserPreferencesRepository>()),
    );
    gh.lazySingleton<_i922.GetUserPreferencesUseCase>(
      () => _i922.GetUserPreferencesUseCase(
        gh<_i796.UserPreferencesRepository>(),
      ),
    );
    gh.lazySingleton<_i434.GetUserThemeUseCase>(
      () => _i434.GetUserThemeUseCase(gh<_i796.UserPreferencesRepository>()),
    );
    gh.lazySingleton<_i73.SetUserLanguageUseCase>(
      () => _i73.SetUserLanguageUseCase(gh<_i796.UserPreferencesRepository>()),
    );
    gh.lazySingleton<_i189.SetUserNotificationsUseCase>(
      () => _i189.SetUserNotificationsUseCase(
        gh<_i796.UserPreferencesRepository>(),
      ),
    );
    gh.lazySingleton<_i212.SetUserThemeUseCase>(
      () => _i212.SetUserThemeUseCase(gh<_i796.UserPreferencesRepository>()),
    );
    gh.factory<_i1005.LocaleBloc>(
      () => _i1005.LocaleBloc(
        gh<_i973.GetUserLanguageUseCase>(),
        gh<_i73.SetUserLanguageUseCase>(),
      ),
    );
    gh.factory<_i8.NotificationsBloc>(
      () => _i8.NotificationsBloc(
        gh<_i922.GetUserPreferencesUseCase>(),
        gh<_i189.SetUserNotificationsUseCase>(),
      ),
    );
    gh.factory<_i86.ThemeBloc>(
      () => _i86.ThemeBloc(
        gh<_i434.GetUserThemeUseCase>(),
        gh<_i212.SetUserThemeUseCase>(),
      ),
    );
  }
}

class _$SettingsApiModule extends _i906.SettingsApiModule {}
