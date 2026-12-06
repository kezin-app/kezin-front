// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_api/admin_api.dart' as _i35;
import 'package:admin_users/src/common/data/fakes/fake_users_store.dart'
    as _i353;
import 'package:admin_users/src/features/account_deletions/data/datasources/account_deletion_remote_data_source.dart'
    as _i662;
import 'package:admin_users/src/features/account_deletions/data/datasources/fake_account_deletion_remote_data_source.dart'
    as _i902;
import 'package:admin_users/src/features/account_deletions/data/repositories/account_deletion_repository_impl.dart'
    as _i537;
import 'package:admin_users/src/features/account_deletions/domain/repositories/account_deletion_repository.dart'
    as _i342;
import 'package:admin_users/src/features/account_deletions/domain/usecases/list_account_deletions_use_case.dart'
    as _i1039;
import 'package:admin_users/src/features/account_deletions/presentation/blocs/account_deletions_bloc.dart'
    as _i606;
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
import 'package:admin_users/src/features/staff_accounts/data/datasources/fake_staff_account_remote_data_source.dart'
    as _i156;
import 'package:admin_users/src/features/staff_accounts/data/datasources/staff_account_remote_data_source.dart'
    as _i688;
import 'package:admin_users/src/features/staff_accounts/data/repositories/staff_account_repository_impl.dart'
    as _i1053;
import 'package:admin_users/src/features/staff_accounts/domain/repositories/staff_account_repository.dart'
    as _i1063;
import 'package:admin_users/src/features/staff_accounts/domain/usecases/apply_staff_account_action_use_case.dart'
    as _i898;
import 'package:admin_users/src/features/staff_accounts/domain/usecases/create_staff_account_use_case.dart'
    as _i772;
import 'package:admin_users/src/features/staff_accounts/domain/usecases/list_staff_accounts_use_case.dart'
    as _i885;
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_account_action_bloc.dart'
    as _i797;
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_account_create_bloc.dart'
    as _i794;
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_accounts_bloc.dart'
    as _i861;
import 'package:admin_users/src/features/user_profile/data/datasources/commercial_badge_remote_data_source.dart'
    as _i359;
import 'package:admin_users/src/features/user_profile/data/datasources/fake_commercial_badge_remote_data_source.dart'
    as _i658;
import 'package:admin_users/src/features/user_profile/data/datasources/fake_legal_hold_remote_data_source.dart'
    as _i972;
import 'package:admin_users/src/features/user_profile/data/datasources/fake_user_profile_remote_data_source.dart'
    as _i577;
import 'package:admin_users/src/features/user_profile/data/datasources/fake_user_tab_remote_data_source.dart'
    as _i995;
import 'package:admin_users/src/features/user_profile/data/datasources/legal_hold_remote_data_source.dart'
    as _i225;
import 'package:admin_users/src/features/user_profile/data/datasources/user_profile_remote_data_source.dart'
    as _i911;
import 'package:admin_users/src/features/user_profile/data/datasources/user_tab_remote_data_source.dart'
    as _i21;
import 'package:admin_users/src/features/user_profile/data/repositories/commercial_badge_repository_impl.dart'
    as _i223;
import 'package:admin_users/src/features/user_profile/data/repositories/legal_hold_repository_impl.dart'
    as _i531;
import 'package:admin_users/src/features/user_profile/data/repositories/user_profile_repository_impl.dart'
    as _i564;
import 'package:admin_users/src/features/user_profile/domain/repositories/commercial_badge_repository.dart'
    as _i376;
import 'package:admin_users/src/features/user_profile/domain/repositories/legal_hold_repository.dart'
    as _i967;
import 'package:admin_users/src/features/user_profile/domain/repositories/user_profile_repository.dart'
    as _i610;
import 'package:admin_users/src/features/user_profile/domain/usecases/get_user_profile_use_case.dart'
    as _i481;
import 'package:admin_users/src/features/user_profile/domain/usecases/load_user_tab_use_case.dart'
    as _i348;
import 'package:admin_users/src/features/user_profile/domain/usecases/place_legal_hold_use_case.dart'
    as _i136;
import 'package:admin_users/src/features/user_profile/domain/usecases/release_legal_hold_use_case.dart'
    as _i497;
import 'package:admin_users/src/features/user_profile/domain/usecases/set_commercial_badge_use_case.dart'
    as _i825;
import 'package:admin_users/src/features/user_profile/presentation/blocs/commercial_badge_bloc.dart'
    as _i141;
import 'package:admin_users/src/features/user_profile/presentation/blocs/legal_hold_place_bloc.dart'
    as _i433;
import 'package:admin_users/src/features/user_profile/presentation/blocs/legal_hold_release_bloc.dart'
    as _i114;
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
import 'package:admin_users/src/features/user_search/domain/usecases/get_users_section_access_use_case.dart'
    as _i101;
import 'package:admin_users/src/features/user_search/domain/usecases/search_users_use_case.dart'
    as _i53;
import 'package:admin_users/src/features/user_search/presentation/blocs/user_search/user_search_bloc.dart'
    as _i1037;
import 'package:admin_users/src/features/user_search/presentation/blocs/users_section_access/users_section_access_bloc.dart'
    as _i39;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

const String _fake = 'fake';
const String _real = 'real';

class AdminUsersPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i353.FakeUsersStore>(() => _i353.FakeUsersStore());
    gh.lazySingleton<_i225.LegalHoldRemoteDataSource>(
      () => _i972.FakeLegalHoldRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
        gh<_i353.FakeUsersStore>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i662.AccountDeletionRemoteDataSource>(
      () => _i902.FakeAccountDeletionRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
        gh<_i353.FakeUsersStore>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i359.CommercialBadgeRemoteDataSource>(
      () => _i658.FakeCommercialBadgeRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
        gh<_i353.FakeUsersStore>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i911.UserProfileRemoteDataSource>(
      () => _i577.FakeUserProfileRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
        gh<_i353.FakeUsersStore>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i688.StaffAccountRemoteDataSource>(
      () => _i156.FakeStaffAccountRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i55.DataRequestRemoteDataSource>(
      () => _i645.FakeDataRequestRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
        gh<_i353.FakeUsersStore>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i225.LegalHoldRemoteDataSource>(
      () => _i225.LegalHoldRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i185.UserSearchRemoteDataSource>(
      () => _i185.UserSearchRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i688.StaffAccountRemoteDataSource>(
      () => _i688.StaffAccountRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i55.DataRequestRemoteDataSource>(
      () => _i55.DataRequestRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i21.UserTabRemoteDataSource>(
      () => _i21.UserTabRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i21.UserTabRemoteDataSource>(
      () => _i995.FakeUserTabRemoteDataSource(),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i596.DataRequestRepository>(
      () => _i938.DataRequestRepositoryImpl(
        gh<_i55.DataRequestRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i662.AccountDeletionRemoteDataSource>(
      () => _i662.AccountDeletionRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i359.CommercialBadgeRemoteDataSource>(
      () => _i359.CommercialBadgeRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i911.UserProfileRemoteDataSource>(
      () => _i911.UserProfileRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i185.UserSearchRemoteDataSource>(
      () => _i108.FakeUserSearchRemoteDataSource(),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i101.GetUsersSectionAccessUseCase>(
      () => _i101.GetUsersSectionAccessUseCase(
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i1063.StaffAccountRepository>(
      () => _i1053.StaffAccountRepositoryImpl(
        gh<_i688.StaffAccountRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i967.LegalHoldRepository>(
      () =>
          _i531.LegalHoldRepositoryImpl(gh<_i225.LegalHoldRemoteDataSource>()),
    );
    gh.lazySingleton<_i342.AccountDeletionRepository>(
      () => _i537.AccountDeletionRepositoryImpl(
        gh<_i662.AccountDeletionRemoteDataSource>(),
      ),
    );
    gh.factory<_i39.UsersSectionAccessBloc>(
      () =>
          _i39.UsersSectionAccessBloc(gh<_i101.GetUsersSectionAccessUseCase>()),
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
    gh.lazySingleton<_i376.CommercialBadgeRepository>(
      () => _i223.CommercialBadgeRepositoryImpl(
        gh<_i359.CommercialBadgeRemoteDataSource>(),
      ),
    );
    gh.factory<_i34.DataRequestVerifyBloc>(
      () => _i34.DataRequestVerifyBloc(gh<_i242.VerifyDataRequestUseCase>()),
    );
    gh.lazySingleton<_i136.PlaceLegalHoldUseCase>(
      () => _i136.PlaceLegalHoldUseCase(
        gh<_i967.LegalHoldRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i497.ReleaseLegalHoldUseCase>(
      () => _i497.ReleaseLegalHoldUseCase(
        gh<_i967.LegalHoldRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i302.UserSearchRepository>(
      () => _i548.UserSearchRepositoryImpl(
        gh<_i185.UserSearchRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i610.UserProfileRepository>(
      () => _i564.UserProfileRepositoryImpl(
        gh<_i911.UserProfileRemoteDataSource>(),
        gh<_i21.UserTabRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i898.ApplyStaffAccountActionUseCase>(
      () => _i898.ApplyStaffAccountActionUseCase(
        gh<_i1063.StaffAccountRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i772.CreateStaffAccountUseCase>(
      () => _i772.CreateStaffAccountUseCase(
        gh<_i1063.StaffAccountRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i885.ListStaffAccountsUseCase>(
      () => _i885.ListStaffAccountsUseCase(
        gh<_i1063.StaffAccountRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i825.SetCommercialBadgeUseCase>(
      () => _i825.SetCommercialBadgeUseCase(
        gh<_i376.CommercialBadgeRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i1039.ListAccountDeletionsUseCase>(
      () => _i1039.ListAccountDeletionsUseCase(
        gh<_i342.AccountDeletionRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i794.StaffAccountCreateBloc>(
      () => _i794.StaffAccountCreateBloc(gh<_i772.CreateStaffAccountUseCase>()),
    );
    gh.factory<_i141.CommercialBadgeBloc>(
      () => _i141.CommercialBadgeBloc(gh<_i825.SetCommercialBadgeUseCase>()),
    );
    gh.factory<_i797.StaffAccountActionBloc>(
      () => _i797.StaffAccountActionBloc(
        gh<_i898.ApplyStaffAccountActionUseCase>(),
      ),
    );
    gh.factory<_i189.DataRequestsBloc>(
      () => _i189.DataRequestsBloc(gh<_i691.ListDataRequestsUseCase>()),
    );
    gh.factory<_i575.DataRequestCreateBloc>(
      () => _i575.DataRequestCreateBloc(gh<_i166.CreateDataRequestUseCase>()),
    );
    gh.factory<_i606.AccountDeletionsBloc>(
      () =>
          _i606.AccountDeletionsBloc(gh<_i1039.ListAccountDeletionsUseCase>()),
    );
    gh.factory<_i308.DataRequestExecuteBloc>(
      () => _i308.DataRequestExecuteBloc(gh<_i954.ExecuteDataRequestUseCase>()),
    );
    gh.factory<_i114.LegalHoldReleaseBloc>(
      () => _i114.LegalHoldReleaseBloc(gh<_i497.ReleaseLegalHoldUseCase>()),
    );
    gh.factory<_i433.LegalHoldPlaceBloc>(
      () => _i433.LegalHoldPlaceBloc(gh<_i136.PlaceLegalHoldUseCase>()),
    );
    gh.lazySingleton<_i53.SearchUsersUseCase>(
      () => _i53.SearchUsersUseCase(
        gh<_i302.UserSearchRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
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
    gh.factory<_i861.StaffAccountsBloc>(
      () => _i861.StaffAccountsBloc(gh<_i885.ListStaffAccountsUseCase>()),
    );
    gh.factory<_i1037.UserSearchBloc>(
      () => _i1037.UserSearchBloc(gh<_i53.SearchUsersUseCase>()),
    );
    gh.factory<_i719.UserProfileBloc>(
      () => _i719.UserProfileBloc(gh<_i481.GetUserProfileUseCase>()),
    );
    gh.factory<_i933.UserTabBloc>(
      () => _i933.UserTabBloc(gh<_i348.LoadUserTabUseCase>()),
    );
  }
}
