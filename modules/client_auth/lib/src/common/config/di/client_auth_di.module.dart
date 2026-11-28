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
import 'package:client_auth/src/features/registration/data/api/kezin_registration_api.dart'
    as _i1057;
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart'
    as _i740;
import 'package:client_auth/src/features/registration/data/di/registration_api_module.dart'
    as _i603;
import 'package:client_auth/src/features/registration/data/repositories/registration_repository_impl.dart'
    as _i68;
import 'package:client_auth/src/features/registration/data/repositories/static_legal_documents_repository.dart'
    as _i557;
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart'
    as _i413;
import 'package:client_auth/src/features/registration/domain/repositories/registration_repository.dart'
    as _i961;
import 'package:client_auth/src/features/registration/domain/usecases/check_registration_age_use_case.dart'
    as _i553;
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart'
    as _i165;
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart'
    as _i207;
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart'
    as _i261;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientAuthPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final authApiModule = _$AuthApiModule();
    final registrationApiModule = _$RegistrationApiModule();
    gh.lazySingleton<_i553.CheckRegistrationAgeUseCase>(
      () => _i553.CheckRegistrationAgeUseCase(),
    );
    gh.singleton<_i413.LegalDocumentsRepository>(
      () => _i557.StaticLegalDocumentsRepository(),
    );
    gh.lazySingleton<_i300.KezinAuthApi>(
      () => authApiModule.authApi(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.lazySingleton<_i1057.KezinRegistrationApi>(
      () => registrationApiModule.registrationApi(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.singleton<_i811.RegistrationTokenHolder>(
      () => _i445.InMemoryRegistrationTokenHolder(),
    );
    gh.lazySingleton<_i165.LoadRegistrationDataUseCase>(
      () => _i165.LoadRegistrationDataUseCase(
        gh<_i413.LegalDocumentsRepository>(),
        gh<_i811.CatalogRepository>(),
      ),
    );
    gh.singleton<_i279.AuthRemoteDataSource>(
      () => _i279.AuthRemoteDataSourceImpl(gh<_i300.KezinAuthApi>()),
    );
    gh.singleton<_i740.RegistrationRemoteDataSource>(
      () => _i740.RegistrationRemoteDataSourceImpl(
        gh<_i1057.KezinRegistrationApi>(),
      ),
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
    gh.singleton<_i961.RegistrationRepository>(
      () => _i68.RegistrationRepositoryImpl(
        gh<_i740.RegistrationRemoteDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.DeviceInfoService>(),
      ),
    );
    gh.lazySingleton<_i207.RegisterUserUseCase>(
      () => _i207.RegisterUserUseCase(
        gh<_i961.RegistrationRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
      ),
    );
    gh.lazySingleton<_i1036.VerifySmsCodeUseCase>(
      () => _i1036.VerifySmsCodeUseCase(
        gh<_i296.AuthRepository>(),
        gh<_i811.RegistrationTokenHolder>(),
      ),
    );
    gh.factory<_i261.RegistrationBloc>(
      () => _i261.RegistrationBloc(
        gh<_i165.LoadRegistrationDataUseCase>(),
        gh<_i553.CheckRegistrationAgeUseCase>(),
        gh<_i207.RegisterUserUseCase>(),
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

class _$RegistrationApiModule extends _i603.RegistrationApiModule {}
