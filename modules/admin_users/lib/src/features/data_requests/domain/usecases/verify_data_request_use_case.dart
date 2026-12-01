import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/verify_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/repositories/data_request_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Confirms the code the person read back (BRQ-13 A12, D-11). Only Admin
/// and Super admin do it. A code that is not six digits is refused before
/// any request as `OTP_CODE_INVALID`, so a typo costs none of the five
/// tries; after five wrong codes or 30 minutes the server rejects the
/// request for good.
@lazySingleton
class VerifyDataRequestUseCase
    extends UseCase<DataRequest, VerifyDataRequestParams> {
  VerifyDataRequestUseCase(this._repository, this._session);

  final DataRequestRepository _repository;
  final AdminStaffSessionContract _session;

  static final _digits = RegExp(r'^\d{6}$');

  @override
  FutureEither<DataRequest> call(VerifyDataRequestParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role != AdminStaffRole.admin &&
        staff.role != AdminStaffRole.superAdmin) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final code = params.code.trim();
    if (!_digits.hasMatch(code)) {
      return Left(usersRefusal(source, 400, 'OTP_CODE_INVALID'));
    }
    final result = await _repository.verify(
      VerifyDataRequestParams(
        userId: params.userId,
        requestId: params.requestId,
        code: code,
      ),
    );
    unawaited(result.trackUsersUseCase('verify_data_request'));
    return result;
  }
}
