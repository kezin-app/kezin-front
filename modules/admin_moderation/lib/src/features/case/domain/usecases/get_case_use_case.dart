import 'dart:async';

import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class GetCaseParams extends Equatable {
  const GetCaseParams(this.caseId);

  final String caseId;

  @override
  List<Object?> get props => [caseId];
}

/// Opens a case (BRQ-13 S1 step 3). Besides the case it works out what the
/// signed-in role may do: Support reads only, so it gets no assignment
/// controls and no list of staff (BRQ-13 4.2); the other roles also get the
/// staff the case can be assigned to. A list of staff that fails to load
/// leaves only "assign to me" (it never fails the case). The server stays
/// the authority on access: a `403` comes back as a failure.
@lazySingleton
class GetCaseUseCase extends UseCase<OpenedCase, GetCaseParams> {
  GetCaseUseCase(this._repository, this._session);

  final CaseRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<OpenedCase> call(GetCaseParams params) async {
    final result = await _repository.getCase(params.caseId);
    return result.fold(
      (failure) => Future.value(_failed(failure)),
      (detail) async => Right(await _opened(detail)),
    );
  }

  Future<OpenedCase> _opened(CaseDetail detail) async {
    final staff = _session.currentStaff;
    final canAssign = staff != null && staff.role != AdminStaffRole.support;
    var assignable = const <ReportStaffRef>[];
    if (canAssign) {
      final listed = await _repository.listAssignableStaff();
      assignable = listed.fold(
        (_) => const <ReportStaffRef>[],
        (list) => [
          for (final member in list)
            if (member.userId != staff.userId) member,
        ],
      );
    }
    unawaited(
      Analytics.track(
        CaseUseCaseEvent.success(
          'get',
          properties: {'can_assign': canAssign, 'kind': detail.kind.name},
        ),
      ),
    );
    return OpenedCase(
      detail: detail,
      canAssign: canAssign,
      canTriage: canAssign,
      canAct: canAssign,
      assignableStaff: assignable,
      staffId: staff?.userId,
    );
  }

  Either<Failure, OpenedCase> _failed(Failure failure) {
    unawaited(
      Analytics.track(
        CaseUseCaseEvent.failure(
          'get',
          properties: {
            AnalyticsPropertyKeys.failureType: failure.details?.type.name,
            AnalyticsPropertyKeys.failureSource: failure.source,
          },
        ),
      ),
    );
    return Left(failure);
  }
}
