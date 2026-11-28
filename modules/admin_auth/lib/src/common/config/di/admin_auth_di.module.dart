// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_api/admin_api.dart' as _i35;
import 'package:admin_auth/src/common/data/stores/staff_session_store.dart'
    as _i76;
import 'package:admin_auth/src/features/password_setup/data/datasources/fake_password_setup_remote_data_source.dart'
    as _i262;
import 'package:admin_auth/src/features/password_setup/data/datasources/password_setup_remote_data_source.dart'
    as _i292;
import 'package:admin_auth/src/features/password_setup/data/repositories/password_setup_repository_impl.dart'
    as _i823;
import 'package:admin_auth/src/features/password_setup/domain/repositories/password_setup_repository.dart'
    as _i204;
import 'package:admin_auth/src/features/password_setup/domain/usecases/set_up_password_use_case.dart'
    as _i533;
import 'package:admin_auth/src/features/password_setup/presentation/blocs/password_setup/password_setup_bloc.dart'
    as _i510;
import 'package:admin_auth/src/features/session/data/repositories/session_repository_impl.dart'
    as _i496;
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart'
    as _i160;
import 'package:admin_auth/src/features/session/domain/usecases/get_current_session_use_case.dart'
    as _i208;
import 'package:admin_auth/src/features/session/domain/usecases/sign_out_use_case.dart'
    as _i928;
import 'package:admin_auth/src/features/session/presentation/blocs/session/session_bloc.dart'
    as _i1014;
import 'package:admin_auth/src/features/sign_in/data/datasources/fake_sign_in_remote_data_source.dart'
    as _i380;
import 'package:admin_auth/src/features/sign_in/data/datasources/sign_in_remote_data_source.dart'
    as _i320;
import 'package:admin_auth/src/features/sign_in/data/repositories/sign_in_repository_impl.dart'
    as _i742;
import 'package:admin_auth/src/features/sign_in/domain/repositories/sign_in_repository.dart'
    as _i308;
import 'package:admin_auth/src/features/sign_in/domain/usecases/sign_in_use_case.dart'
    as _i702;
import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart'
    as _i586;
import 'package:injectable/injectable.dart' as _i526;

class AdminAuthPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i320.SignInRemoteDataSource>(
      () => _i380.FakeSignInRemoteDataSource(),
    );
    gh.lazySingleton<_i76.StaffSessionStore>(
      () => _i76.StaffSessionStore(gh<_i35.StaffAccessTokenStore>()),
    );
    gh.singleton<_i292.PasswordSetupRemoteDataSource>(
      () => _i262.FakePasswordSetupRemoteDataSource(),
    );
    gh.lazySingleton<_i204.PasswordSetupRepository>(
      () => _i823.PasswordSetupRepositoryImpl(
        gh<_i292.PasswordSetupRemoteDataSource>(),
      ),
    );
    gh.singleton<_i160.SessionRepository>(
      () => _i496.SessionRepositoryImpl(gh<_i76.StaffSessionStore>()),
    );
    gh.lazySingleton<_i533.SetUpPasswordUseCase>(
      () => _i533.SetUpPasswordUseCase(gh<_i204.PasswordSetupRepository>()),
    );
    gh.lazySingleton<_i208.GetCurrentSessionUseCase>(
      () => _i208.GetCurrentSessionUseCase(gh<_i160.SessionRepository>()),
    );
    gh.lazySingleton<_i928.SignOutUseCase>(
      () => _i928.SignOutUseCase(gh<_i160.SessionRepository>()),
    );
    gh.factory<_i1014.SessionBloc>(
      () => _i1014.SessionBloc(
        gh<_i208.GetCurrentSessionUseCase>(),
        gh<_i928.SignOutUseCase>(),
      ),
    );
    gh.factoryParam<_i510.PasswordSetupBloc, String?, dynamic>(
      (
        token,
        _,
      ) => _i510.PasswordSetupBloc(
        gh<_i533.SetUpPasswordUseCase>(),
        token,
      ),
    );
    gh.lazySingleton<_i308.SignInRepository>(
      () => _i742.SignInRepositoryImpl(
        gh<_i320.SignInRemoteDataSource>(),
        gh<_i76.StaffSessionStore>(),
      ),
    );
    gh.lazySingleton<_i702.SignInUseCase>(
      () => _i702.SignInUseCase(gh<_i308.SignInRepository>()),
    );
    gh.factory<_i586.SignInBloc>(
      () => _i586.SignInBloc(gh<_i702.SignInUseCase>()),
    );
  }
}
