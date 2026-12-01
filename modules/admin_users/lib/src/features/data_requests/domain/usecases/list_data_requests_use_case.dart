import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/list_data_requests_params.dart';
import 'package:admin_users/src/features/data_requests/domain/repositories/data_request_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Lists the data-subject requests of a user (BRQ-13 S3 step 3, R8). Super
/// admin and Admin manage them, Support reads them; a moderator does not see
/// them (BRQ-13 4.2) and no request is made for one. The server stays the
/// authority (`403`).
@lazySingleton
class ListDataRequestsUseCase
    extends UseCase<OpenedDataRequests, ListDataRequestsParams> {
  ListDataRequestsUseCase(this._repository, this._session);

  final DataRequestRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<OpenedDataRequests> call(ListDataRequestsParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    final role = staff.role;
    if (role == AdminStaffRole.moderator) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    if (params.userId.trim().isEmpty) {
      return Left(usersRefusal(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.list(params);
    unawaited(result.trackUsersUseCase('list_data_requests'));
    return result.map(
      (page) => OpenedDataRequests(
        page: page,
        canManage:
            role == AdminStaffRole.admin || role == AdminStaffRole.superAdmin,
      ),
    );
  }
}
