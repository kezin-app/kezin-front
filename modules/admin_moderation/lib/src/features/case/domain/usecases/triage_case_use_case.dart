import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class TriageCaseParams extends Equatable {
  const TriageCaseParams({
    required this.caseId,
    required this.severity,
    this.note,
  });

  final String caseId;
  final ReportSeverity severity;
  final String? note;

  @override
  List<Object?> get props => [caseId, severity, note];
}

/// Sets the severity S1 to S4 of a case at triage, with an optional note
/// (BRQ-13 S1 step 4, R1, R5). Support is read-only: with that role (or
/// nobody signed in) it makes no request and fails as forbidden (BRQ-13
/// 4.2). The note is trimmed and an empty one is sent as null. The server
/// moves the case to triaged and recomputes the target deadline; the legal
/// deadline stays as it was, and the client computes none. Whether an S1
/// case then needs its interim measure is read from the returned case.
@lazySingleton
class TriageCaseUseCase extends UseCase<CaseDetail, TriageCaseParams> {
  TriageCaseUseCase(this._repository, this._session);

  /// Longest note the contract accepts.
  static const noteMaxLength = 1000;

  final CaseRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<CaseDetail> call(TriageCaseParams params) async {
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
    final trimmed = params.note?.trim();
    final note = trimmed == null || trimmed.isEmpty
        ? null
        : trimmed.length > noteMaxLength
        ? trimmed.substring(0, noteMaxLength)
        : trimmed;
    final result = await _repository.triageCase(
      caseId: params.caseId,
      severity: params.severity,
      note: note,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          CaseUseCaseEvent.failure(
            'triage',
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
            'triage',
            properties: {'severity': params.severity.name},
          ),
        ),
      ),
    );
    return result;
  }
}
