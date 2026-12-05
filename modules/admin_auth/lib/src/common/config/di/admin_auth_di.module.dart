// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_api/admin_api.dart' as _i35;
import 'package:admin_auth/src/common/data/fakes/fake_staff_auth_server.dart'
    as _i447;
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
import 'package:admin_auth/src/features/sign_in/data/datasources/fake_sign_in_remote_data_source.dart'
    as _i380;
import 'package:admin_auth/src/features/sign_in/data/datasources/sign_in_remote_data_source.dart'
    as _i320;
import 'package:admin_auth/src/features/sign_in/data/repositories/sign_in_repository_impl.dart'
    as _i742;
import 'package:admin_auth/src/features/sign_in/domain/repositories/sign_in_repository.dart'
    as _i308;
import 'package:admin_auth/src/features/sign_in/domain/usecases/get_session_end_reason_use_case.dart'
    as _i1042;
import 'package:admin_auth/src/features/sign_in/domain/usecases/sign_in_use_case.dart'
    as _i702;
import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart'
    as _i586;
import 'package:admin_auth/src/features/staff_session/data/adapters/admin_staff_session_reader.dart'
    as _i351;
import 'package:admin_auth/src/features/staff_session/data/adapters/staff_session_renewal_adapter.dart'
    as _i504;
import 'package:admin_auth/src/features/staff_session/data/datasources/fake_staff_session_remote_data_source.dart'
    as _i1046;
import 'package:admin_auth/src/features/staff_session/data/datasources/staff_session_remote_data_source.dart'
    as _i410;
import 'package:admin_auth/src/features/staff_session/data/repositories/staff_session_repository_impl.dart'
    as _i996;
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart'
    as _i995;
import 'package:admin_auth/src/features/staff_session/domain/usecases/renew_staff_session_use_case.dart'
    as _i463;
import 'package:admin_auth/src/features/staff_session/domain/usecases/restore_staff_session_use_case.dart'
    as _i844;
import 'package:admin_auth/src/features/staff_session/domain/usecases/sign_out_staff_use_case.dart'
    as _i788;
import 'package:admin_auth/src/features/staff_session/domain/usecases/watch_staff_session_end_use_case.dart'
    as _i403;
import 'package:admin_auth/src/features/staff_session/presentation/blocs/staff_session/staff_session_bloc.dart'
    as _i726;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

const String _real = 'real';
const String _fake = 'fake';

class AdminAuthPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i447.FakeStaffAuthServer>(
      () => _i447.FakeStaffAuthServer(),
    );
    gh.lazySingleton<_i76.StaffSessionStore>(
      () => _i76.StaffSessionStore(gh<_i35.StaffAccessTokenStore>()),
    );
    gh.lazySingleton<_i410.StaffSessionRemoteDataSource>(
      () => _i410.StaffSessionRemoteDataSourceImpl(
        gh<_i35.AdminApi>(),
        gh<_i35.AdminAuthRefreshClient>(),
      ),
      registerFor: {_real},
    );
    gh.lazySingleton<_i191.AdminStaffSessionContract>(
      () => _i351.AdminStaffSessionReader(gh<_i76.StaffSessionStore>()),
    );
    gh.singleton<_i320.SignInRemoteDataSource>(
      () => _i380.FakeSignInRemoteDataSource(gh<_i447.FakeStaffAuthServer>()),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i320.SignInRemoteDataSource>(
      () => _i320.SignInRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.singleton<_i292.PasswordSetupRemoteDataSource>(
      () => _i262.FakePasswordSetupRemoteDataSource(),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i292.PasswordSetupRemoteDataSource>(
      () => _i292.PasswordSetupRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.singleton<_i410.StaffSessionRemoteDataSource>(
      () => _i1046.FakeStaffSessionRemoteDataSource(
        gh<_i447.FakeStaffAuthServer>(),
        gh<_i35.StaffAccessTokenStore>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i308.SignInRepository>(
      () => _i742.SignInRepositoryImpl(
        gh<_i320.SignInRemoteDataSource>(),
        gh<_i76.StaffSessionStore>(),
      ),
    );
    gh.lazySingleton<_i1042.GetSessionEndReasonUseCase>(
      () => _i1042.GetSessionEndReasonUseCase(gh<_i308.SignInRepository>()),
    );
    gh.lazySingleton<_i702.SignInUseCase>(
      () => _i702.SignInUseCase(gh<_i308.SignInRepository>()),
    );
    gh.lazySingleton<_i204.PasswordSetupRepository>(
      () => _i823.PasswordSetupRepositoryImpl(
        gh<_i292.PasswordSetupRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i533.SetUpPasswordUseCase>(
      () => _i533.SetUpPasswordUseCase(gh<_i204.PasswordSetupRepository>()),
    );
    gh.lazySingleton<_i995.StaffSessionRepository>(
      () => _i996.StaffSessionRepositoryImpl(
        gh<_i410.StaffSessionRemoteDataSource>(),
        gh<_i76.StaffSessionStore>(),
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
    gh.lazySingleton<_i463.RenewStaffSessionUseCase>(
      () => _i463.RenewStaffSessionUseCase(gh<_i995.StaffSessionRepository>()),
    );
    gh.lazySingleton<_i844.RestoreStaffSessionUseCase>(
      () =>
          _i844.RestoreStaffSessionUseCase(gh<_i995.StaffSessionRepository>()),
    );
    gh.lazySingleton<_i788.SignOutStaffUseCase>(
      () => _i788.SignOutStaffUseCase(gh<_i995.StaffSessionRepository>()),
    );
    gh.lazySingleton<_i403.WatchStaffSessionEndUseCase>(
      () =>
          _i403.WatchStaffSessionEndUseCase(gh<_i995.StaffSessionRepository>()),
    );
    gh.lazySingleton<_i35.StaffSessionRenewal>(
      () => _i504.StaffSessionRenewalAdapter(
        gh<_i463.RenewStaffSessionUseCase>(),
      ),
    );
    gh.factory<_i586.SignInBloc>(
      () => _i586.SignInBloc(
        gh<_i702.SignInUseCase>(),
        gh<_i1042.GetSessionEndReasonUseCase>(),
      ),
    );
    gh.factory<_i726.StaffSessionBloc>(
      () => _i726.StaffSessionBloc(
        gh<_i844.RestoreStaffSessionUseCase>(),
        gh<_i788.SignOutStaffUseCase>(),
        gh<_i403.WatchStaffSessionEndUseCase>(),
      ),
    );
  }
}
