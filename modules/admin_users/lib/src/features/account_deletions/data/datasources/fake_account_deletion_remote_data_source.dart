import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_users/src/common/data/fakes/fake_users_store.dart';
import 'package:admin_users/src/features/account_deletions/data/datasources/account_deletion_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// A stand-in for `admin_users_list_account_deletions`
/// (`AdminBackend.fakeEnvironment`, offline work and tests) (BRQ-13 R8, A11):
/// the jobs of [FakeUsersStore] sorted by due date, earliest first. A job whose
/// user has an active legal hold is `partially_held` with its held scopes.
/// Moderators are `FORBIDDEN`.
@LazySingleton(
  as: AccountDeletionRemoteDataSource,
  env: [AdminBackend.fakeEnvironment],
)
class FakeAccountDeletionRemoteDataSource
    implements AccountDeletionRemoteDataSource {
  FakeAccountDeletionRemoteDataSource(this._session, this._store);

  final AdminStaffSessionContract _session;
  final FakeUsersStore _store;

  @override
  Future<AdminAccountDeletionPageResponse> list({
    required int page,
    required int limit,
  }) async {
    final staff = _session.currentStaff;
    if (staff == null) throw _error(401, 'UNAUTHORIZED');
    if (staff.role == AdminStaffRole.moderator) throw _error(403, 'FORBIDDEN');
    final all = _store.deletions()..sort((a, b) => a.dueOn.compareTo(b.dueOn));
    final items = all.skip((page - 1) * limit).take(limit).toList();
    final pages = all.isEmpty ? 1 : (all.length / limit).ceil();
    return AdminAccountDeletionPageResponse(
      items: items,
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: all.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  DioException _error(int status, String code) => fakeAdminApiError(
    path: '/v1/admin/account-deletions',
    method: 'GET',
    statusCode: status,
    errorCode: code,
  );
}
