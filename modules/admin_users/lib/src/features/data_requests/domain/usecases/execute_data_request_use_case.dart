import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/execute_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/repositories/data_request_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Runs "Export data" or "Execute deletion" of a verified request (BRQ-13
/// S3 step 3, R7, R8, A11, A12, AC9). Only Admin and Super admin run one;
/// the server refuses a request that is not verified.
@lazySingleton
class ExecuteDataRequestUseCase
    extends UseCase<DataRequest, ExecuteDataRequestParams> {
  ExecuteDataRequestUseCase(this._repository, this._session);

  final DataRequestRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<DataRequest> call(ExecuteDataRequestParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role != AdminStaffRole.admin &&
        staff.role != AdminStaffRole.superAdmin) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final result = await _repository.execute(params);
    unawaited(result.trackUsersUseCase('execute_data_request'));
    return result;
  }
}
