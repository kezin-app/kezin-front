import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account_action_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/repositories/staff_account_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Changes the role of a staff account, disables or enables it, signs the
/// member out everywhere or issues a new setup link (BRQ-13 4.2, R11, R6,
/// Q-ADMIN-USERS-4, D-33). Only the super admin does it, with a reason of 5 to
/// 1000 characters. Changing one's own role or disabling oneself is refused
/// before any request (`ADMIN_STAFF_SELF_CHANGE_FORBIDDEN`); the last active
/// super admin is the server's to protect (`ADMIN_STAFF_LAST_SUPER_ADMIN`).
@lazySingleton
class ApplyStaffAccountActionUseCase
    extends UseCase<StaffActionOutcome, StaffAccountActionParams> {
  ApplyStaffAccountActionUseCase(this._repository, this._session);

  final StaffAccountRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<StaffActionOutcome> call(
    StaffAccountActionParams params,
  ) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role != AdminStaffRole.superAdmin) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final reason = params.reason.trim();
    if (!AdminUsersRules.isValidReason(reason) ||
        (params.kind == StaffAccountActionKind.changeRole &&
            params.role == null)) {
      return Left(usersRefusal(source, 422, 'VALIDATION_ERROR'));
    }
    final own = params.userId == staff.userId;
    if (own &&
        (params.kind == StaffAccountActionKind.changeRole ||
            params.kind == StaffAccountActionKind.disable)) {
      return Left(
        usersRefusal(source, 409, 'ADMIN_STAFF_SELF_CHANGE_FORBIDDEN'),
      );
    }
    final result = await _repository.apply(
      StaffAccountActionParams(
        kind: params.kind,
        userId: params.userId,
        reason: reason,
        role: params.role,
      ),
    );
    unawaited(
      result.trackUsersUseCase(
        'staff_account_${params.kind.name}',
        properties: {'role': params.role?.name},
      ),
    );
    return result;
  }
}
