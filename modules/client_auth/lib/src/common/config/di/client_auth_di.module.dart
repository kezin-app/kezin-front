// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_auth/src/features/auth/data/api/kezin_auth_api.dart'
    as _i300;
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart'
    as _i279;
import 'package:client_auth/src/features/auth/data/di/auth_api_module.dart'
    as _i30;
import 'package:client_auth/src/features/auth/data/repositories/auth_repository_impl.dart'
    as _i201;
import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart'
    as _i445;
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart'
    as _i637;
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart'
    as _i369;
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart'
    as _i296;
import 'package:client_auth/src/features/auth/domain/usecases/request_sms_code_use_case.dart'
    as _i858;
import 'package:client_auth/src/features/auth/domain/usecases/verify_sms_code_use_case.dart'
    as _i1036;
import 'package:client_auth/src/features/auth/presentation/blocs/auth_code/auth_code_bloc.dart'
    as _i216;
import 'package:client_auth/src/features/auth/presentation/blocs/auth_phone/auth_phone_bloc.dart'
    as _i710;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientAuthPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final authApiModule = _$AuthApiModule();
    gh.lazySingleton<_i300.KezinAuthApi>(
      () => authApiModule.authApi(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.singleton<_i811.RegistrationTokenHolder>(
      () => _i445.InMemoryRegistrationTokenHolder(),
    );
    gh.singleton<_i279.AuthRemoteDataSource>(
      () => _i279.AuthRemoteDataSourceImpl(gh<_i300.KezinAuthApi>()),
    );
    gh.singleton<_i296.AuthRepository>(
      () => _i201.AuthRepositoryImpl(
        gh<_i279.AuthRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.DeviceInfoService>(),
      ),
    );
    gh.lazySingleton<_i858.RequestSmsCodeUseCase>(
      () => _i858.RequestSmsCodeUseCase(gh<_i296.AuthRepository>()),
    );
    gh.factory<_i710.AuthPhoneBloc>(
      () => _i710.AuthPhoneBloc(gh<_i858.RequestSmsCodeUseCase>()),
    );
    gh.lazySingleton<_i1036.VerifySmsCodeUseCase>(
      () => _i1036.VerifySmsCodeUseCase(
        gh<_i296.AuthRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
      ),
    );
    gh.factoryParam<
      _i216.AuthCodeBloc,
      _i637.PhoneNumber,
      _i369.SmsCodeRequest
    >(
      (
        phone,
        request,
      ) => _i216.AuthCodeBloc(
        gh<_i1036.VerifySmsCodeUseCase>(),
        gh<_i858.RequestSmsCodeUseCase>(),
        phone,
        request,
      ),
    );
  }
}

class _$AuthApiModule extends _i30.AuthApiModule {}
