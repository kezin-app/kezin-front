// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_users/src/features/data_requests/data/datasources/data_request_remote_data_source.dart'
    as _i55;
import 'package:admin_users/src/features/data_requests/data/datasources/fake_data_request_remote_data_source.dart'
    as _i645;
import 'package:admin_users/src/features/data_requests/data/repositories/data_request_repository_impl.dart'
    as _i938;
import 'package:admin_users/src/features/data_requests/domain/repositories/data_request_repository.dart'
    as _i596;
import 'package:admin_users/src/features/data_requests/domain/usecases/create_data_request_use_case.dart'
    as _i166;
import 'package:admin_users/src/features/data_requests/domain/usecases/execute_data_request_use_case.dart'
    as _i954;
import 'package:admin_users/src/features/data_requests/domain/usecases/list_data_requests_use_case.dart'
    as _i691;
import 'package:admin_users/src/features/data_requests/domain/usecases/verify_data_request_use_case.dart'
    as _i242;
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_create_bloc.dart'
    as _i575;
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_execute_bloc.dart'
    as _i308;
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_verify_bloc.dart'
    as _i34;
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_requests_bloc.dart'
    as _i189;
import 'package:admin_users/src/features/user_profile/data/datasources/fake_user_profile_remote_data_source.dart'
    as _i577;
import 'package:admin_users/src/features/user_profile/data/datasources/user_profile_remote_data_source.dart'
    as _i911;
import 'package:admin_users/src/features/user_profile/data/repositories/user_profile_repository_impl.dart'
    as _i564;
import 'package:admin_users/src/features/user_profile/domain/repositories/user_profile_repository.dart'
    as _i610;
import 'package:admin_users/src/features/user_profile/domain/usecases/get_user_profile_use_case.dart'
    as _i481;
import 'package:admin_users/src/features/user_profile/domain/usecases/load_user_tab_use_case.dart'
    as _i348;
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_profile/user_profile_bloc.dart'
    as _i719;
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_tab/user_tab_bloc.dart'
    as _i933;
import 'package:admin_users/src/features/user_search/data/datasources/fake_user_search_remote_data_source.dart'
    as _i108;
import 'package:admin_users/src/features/user_search/data/datasources/user_search_remote_data_source.dart'
    as _i185;
import 'package:admin_users/src/features/user_search/data/repositories/user_search_repository_impl.dart'
    as _i548;
import 'package:admin_users/src/features/user_search/domain/repositories/user_search_repository.dart'
    as _i302;
import 'package:admin_users/src/features/user_search/domain/usecases/search_users_use_case.dart'
    as _i53;
import 'package:admin_users/src/features/user_search/presentation/blocs/user_search/user_search_bloc.dart'
    as _i1037;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

class AdminUsersPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i185.UserSearchRemoteDataSource>(
      () => _i108.FakeUserSearchRemoteDataSource(),
    );
    gh.singleton<_i55.DataRequestRemoteDataSource>(
      () => _i645.FakeDataRequestRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i596.DataRequestRepository>(
      () => _i938.DataRequestRepositoryImpl(
        gh<_i55.DataRequestRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i302.UserSearchRepository>(
      () => _i548.UserSearchRepositoryImpl(
        gh<_i185.UserSearchRemoteDataSource>(),
      ),
    );
    gh.singleton<_i911.UserProfileRemoteDataSource>(
      () => _i577.FakeUserProfileRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i166.CreateDataRequestUseCase>(
      () => _i166.CreateDataRequestUseCase(
        gh<_i596.DataRequestRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i954.ExecuteDataRequestUseCase>(
      () => _i954.ExecuteDataRequestUseCase(
        gh<_i596.DataRequestRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i691.ListDataRequestsUseCase>(
      () => _i691.ListDataRequestsUseCase(
        gh<_i596.DataRequestRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i242.VerifyDataRequestUseCase>(
      () => _i242.VerifyDataRequestUseCase(
        gh<_i596.DataRequestRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i189.DataRequestsBloc>(
      () => _i189.DataRequestsBloc(gh<_i691.ListDataRequestsUseCase>()),
    );
    gh.factory<_i575.DataRequestCreateBloc>(
      () => _i575.DataRequestCreateBloc(gh<_i166.CreateDataRequestUseCase>()),
    );
    gh.factory<_i308.DataRequestExecuteBloc>(
      () => _i308.DataRequestExecuteBloc(gh<_i954.ExecuteDataRequestUseCase>()),
    );
    gh.lazySingleton<_i610.UserProfileRepository>(
      () => _i564.UserProfileRepositoryImpl(
        gh<_i911.UserProfileRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i53.SearchUsersUseCase>(
      () => _i53.SearchUsersUseCase(
        gh<_i302.UserSearchRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i34.DataRequestVerifyBloc>(
      () => _i34.DataRequestVerifyBloc(gh<_i242.VerifyDataRequestUseCase>()),
    );
    gh.factory<_i1037.UserSearchBloc>(
      () => _i1037.UserSearchBloc(gh<_i53.SearchUsersUseCase>()),
    );
    gh.lazySingleton<_i481.GetUserProfileUseCase>(
      () => _i481.GetUserProfileUseCase(
        gh<_i610.UserProfileRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i348.LoadUserTabUseCase>(
      () => _i348.LoadUserTabUseCase(
        gh<_i610.UserProfileRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i719.UserProfileBloc>(
      () => _i719.UserProfileBloc(gh<_i481.GetUserProfileUseCase>()),
    );
    gh.factory<_i933.UserTabBloc>(
      () => _i933.UserTabBloc(gh<_i348.LoadUserTabUseCase>()),
    );
  }
}
