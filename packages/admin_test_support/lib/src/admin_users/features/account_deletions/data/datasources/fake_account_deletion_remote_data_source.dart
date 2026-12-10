// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_users_store.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/src/features/account_deletions/data/datasources/account_deletion_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:shared/admin_navigation.dart';

/// A test double for `admin_users_list_account_deletions`
/// (tests only) (BRQ-13 R8, A11):
/// the jobs of [FakeUsersStore] sorted by due date, earliest first. A job whose
/// user has an active legal hold is `partially_held` with its held scopes.
/// Moderators are `FORBIDDEN`.
class FakeAccountDeletionRemoteDataSource
    implements AccountDeletionRemoteDataSource {
  FakeAccountDeletionRemoteDataSource(this._session, this._store);

  final AdminStaffSessionContract _session;
  final FakeUsersStore _store;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'account_deletions.list';

  @override
  Future<AdminAccountDeletionPageResponse> list({
    required int page,
    required int limit,
  }) async {
    await FakeCallControl.instance.enter(listOp);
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
    statusCode: status,
    errorCode: code,
  );
}
