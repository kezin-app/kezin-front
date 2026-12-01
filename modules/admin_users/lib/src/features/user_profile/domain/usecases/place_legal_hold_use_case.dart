import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/place_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/legal_hold_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Places a legal hold with a reason of 5 to 500 characters (BRQ-13 A11,
/// R6). Super admin, Admin and moderators may; Support is refused without a
/// request. A reason outside the limits is refused before any request as
/// `VALIDATION_ERROR`.
@lazySingleton
class PlaceLegalHoldUseCase
    extends UseCase<UserLegalHold, PlaceLegalHoldParams> {
  PlaceLegalHoldUseCase(this._repository, this._session);

  final LegalHoldRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<UserLegalHold> call(PlaceLegalHoldParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final reason = params.reason.trim();
    if (!AdminUsersRules.isValidReason(
      reason,
      max: AdminUsersRules.holdReasonMaxLength,
    )) {
      return Left(usersRefusal(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.place(
      PlaceLegalHoldParams(userId: params.userId, reason: reason),
    );
    unawaited(result.trackUsersUseCase('place_legal_hold'));
    return result;
  }
}
