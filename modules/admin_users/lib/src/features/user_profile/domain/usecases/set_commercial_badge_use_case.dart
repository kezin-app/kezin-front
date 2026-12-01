import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge_params.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/commercial_badge_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Sets or clears the Commercial badge as a moderator, with a reason of 5 to
/// 1000 characters (BRQ-02 S7, A11; BRQ-13 R6). Super admin, Admin and
/// moderators may; Support is refused without a request. A reason outside the
/// limits is refused before any request as `VALIDATION_ERROR`. The server
/// audits the change with the reason.
@lazySingleton
class SetCommercialBadgeUseCase
    extends UseCase<CommercialBadge, CommercialBadgeParams> {
  SetCommercialBadgeUseCase(this._repository, this._session);

  final CommercialBadgeRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<CommercialBadge> call(CommercialBadgeParams params) async {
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
    final result = await _repository.set(
      CommercialBadgeParams(
        userId: params.userId,
        isCommercial: params.isCommercial,
        reason: reason,
      ),
    );
    unawaited(
      result.trackUsersUseCase(
        'set_commercial_badge',
        properties: {'is_commercial': params.isCommercial},
      ),
    );
    return result;
  }
}
