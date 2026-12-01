import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/repositories/staff_account_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Lists the staff accounts (BRQ-13 4.2, 4.7 staffAccount, R11). Only the
/// super admin sees them; any other role is refused without a request. The
/// answer says which account is the member's own, so the screen never offers
/// a role change or a disable on it.
@lazySingleton
class ListStaffAccountsUseCase extends UseCase<OpenedStaffAccounts, int> {
  ListStaffAccountsUseCase(this._repository, this._session);

  final StaffAccountRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<OpenedStaffAccounts> call(int params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role != AdminStaffRole.superAdmin) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final result = await _repository.list(
      page: params < 1 ? 1 : params,
      selfUserId: staff.userId,
    );
    unawaited(result.trackUsersUseCase('list_staff_accounts'));
    return result;
  }
}
