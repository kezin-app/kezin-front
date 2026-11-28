import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class AssignCaseParams extends Equatable {
  const AssignCaseParams({required this.caseId, required this.assignee});

  final String caseId;
  final CaseAssignee assignee;

  @override
  List<Object?> get props => [caseId, assignee];
}

/// Assigns a case to the signed-in staff member or to another one, or
/// unassigns it (BRQ-13 4.7 case.assignee, S1). Support is read-only: with
/// that role (or nobody signed in) it makes no request and fails as
/// forbidden (BRQ-13 4.2). "Me" is resolved here from the staff session.
/// The server gives every open member case of a group the same assignee.
@lazySingleton
class AssignCaseUseCase extends UseCase<CaseDetail, AssignCaseParams> {
  AssignCaseUseCase(this._repository, this._session);

  final CaseRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<CaseDetail> call(AssignCaseParams params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) {
      return Left(UnauthorizedFailure(source: source));
    }
    if (staff.role == AdminStaffRole.support) {
      return Left(
        AdminApiFailure(
          source: source,
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: const FailureDetails(statusCode: 403),
        ),
      );
    }
    final assigneeId = switch (params.assignee) {
      CaseAssigneeMe() => staff.userId,
      CaseAssigneeStaff(:final userId) => userId,
      CaseAssigneeNobody() => null,
    };
    final result = await _repository.assignCase(
      caseId: params.caseId,
      assigneeStaffId: assigneeId,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          CaseUseCaseEvent.failure(
            'assign',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
        ),
      ),
      (_) => unawaited(
        Analytics.track(
          CaseUseCaseEvent.success(
            'assign',
            properties: {'assigned': assigneeId != null},
          ),
        ),
      ),
    );
    return result;
  }
}
