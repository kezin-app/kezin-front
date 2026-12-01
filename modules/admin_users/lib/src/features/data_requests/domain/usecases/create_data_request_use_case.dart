import 'dart:async';

import 'package:admin_users/src/common/domain/analytics/users_use_case_event.dart';
import 'package:admin_users/src/common/domain/failures/users_refusal.dart';
import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/create_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/repositories/data_request_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Registers an export or deletion request received outside the app; the
/// server then sends a code to the registered phone (BRQ-13 S3 step 3, A12,
/// Q-ADMIN-USERS-2). Only Admin and Super admin register one; any other role
/// is refused without a request. A note over 1000 characters is refused
/// before any request. The time it was received is now unless given.
@lazySingleton
class CreateDataRequestUseCase
    extends UseCase<DataRequest, CreateDataRequestParams> {
  CreateDataRequestUseCase(this._repository, this._session);

  final DataRequestRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<DataRequest> call(CreateDataRequestParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role != AdminStaffRole.admin &&
        staff.role != AdminStaffRole.superAdmin) {
      return Left(usersRefusal(source, 403, 'FORBIDDEN'));
    }
    final note = params.note?.trim();
    if (params.userId.trim().isEmpty ||
        (note != null && note.length > AdminUsersRules.noteMaxLength)) {
      return Left(usersRefusal(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.create(
      CreateDataRequestParams(
        userId: params.userId.trim(),
        kind: params.kind,
        channel: params.channel,
        receivedAt: (params.receivedAt ?? DateTime.now()).toUtc(),
        note: note == null || note.isEmpty ? null : note,
      ),
    );
    unawaited(
      result.trackUsersUseCase(
        'create_data_request',
        properties: {'kind': params.kind.name, 'channel': params.channel.name},
      ),
    );
    return result;
  }
}
