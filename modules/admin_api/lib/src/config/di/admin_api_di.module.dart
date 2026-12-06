// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_api/gen/api/admin_api.dart' as _i599;
import 'package:admin_api/src/auth/admin_auth_refresh_client.dart' as _i1015;
import 'package:admin_api/src/config/di/admin_api_module.dart' as _i899;
import 'package:admin_api/src/session/staff_access_token_store.dart' as _i464;
import 'package:core/core.dart' as _i494;
import 'package:dio/dio.dart' as _i361;
import 'package:injectable/injectable.dart' as _i526;

class AdminApiPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final adminApiModule = _$AdminApiModule();
    gh.lazySingleton<_i464.StaffAccessTokenStore>(
      () => _i464.StaffAccessTokenStore(),
    );
    gh.lazySingleton<_i361.Dio>(
      () => adminApiModule.adminApiDio(
        gh<_i494.ApiRequestHeadersProvider>(),
        gh<_i464.StaffAccessTokenStore>(),
        gh<_i494.Talker>(),
      ),
      instanceName: 'adminApiDio',
    );
    gh.lazySingleton<_i599.AdminApi>(
      () => adminApiModule.adminApi(gh<_i361.Dio>(instanceName: 'adminApiDio')),
    );
    gh.lazySingleton<_i1015.AdminAuthRefreshClient>(
      () => adminApiModule.adminAuthRefreshClient(
        gh<_i361.Dio>(instanceName: 'adminApiDio'),
      ),
    );
  }
}

class _$AdminApiModule extends _i899.AdminApiModule {}
