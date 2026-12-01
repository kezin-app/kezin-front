import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/release_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/legal_hold_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Releases a legal hold with a reason of 5 to 1000 characters (BRQ-13 A11,
/// R6). Super admin, Admin and moderators may; Support is refused without a
/// request. A running deletion resumes erasure of the released scope on the
/// server's next run.
@lazySingleton
class ReleaseLegalHoldUseCase
    extends UseCase<UserLegalHold, ReleaseLegalHoldParams> {
  ReleaseLegalHoldUseCase(this._repository, this._session);

  final LegalHoldRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<UserLegalHold> call(ReleaseLegalHoldParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final reason = params.reason.trim();
    if (!AdminUsersRules.isValidReason(reason)) {
      return Left(usersRefusal(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.release(
      ReleaseLegalHoldParams(
        userId: params.userId,
        holdId: params.holdId,
        reason: reason,
      ),
    );
    unawaited(result.trackUsersUseCase('release_legal_hold'));
    return result;
  }
}
