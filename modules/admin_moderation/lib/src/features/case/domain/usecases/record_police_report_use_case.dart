import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/analytics/case_events.dart';
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:admin_moderation/src/features/case/domain/entities/recorded_police_report.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/police_report_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Records that a case was reported to the police (BRQ-13 A9, R6; BRQ-11
/// R5): for a reliably known crime listed in Criminal Code art. 434 the
/// report is made outside the app, and its reference and time are kept here
/// with the case. The record cannot be edited or deleted. Support is
/// read-only: with that role (or nobody signed in) it makes no request and
/// fails as forbidden. A blank or too long reference, a time in the future
/// and a note over 1000 characters are refused before any request
/// (`VALIDATION_ERROR`). The case is reloaded afterwards, so the screen
/// shows what the server has; a failed reload leaves the detail empty and
/// the screen reloads it.
@lazySingleton
class RecordPoliceReportUseCase
    extends UseCase<RecordedPoliceReport, PoliceReportRequest> {
  RecordPoliceReportUseCase(this._reports, this._cases, this._session);

  final PoliceReportRepository _reports;
  final CaseRepository _cases;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<RecordedPoliceReport> call(PoliceReportRequest params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final reference = params.reference.trim();
    final note = params.note?.trim() ?? '';
    if (reference.isEmpty ||
        reference.length > PoliceReportRules.referenceMaxLength ||
        note.length > PoliceReportRules.noteMaxLength ||
        params.reportedAt.isAfter(DateTime.now())) {
      return Left(_failure(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _reports.record(
      PoliceReportRequest(
        caseId: params.caseId,
        reference: reference,
        reportedAt: params.reportedAt,
        note: note.isEmpty ? null : note,
      ),
    );
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            CaseUseCaseEvent.failure(
              'record_police_report',
              properties: {
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return Future.value(Left<Failure, RecordedPoliceReport>(failure));
      },
      (report) async {
        final reloaded = await _cases.getCase(params.caseId);
        unawaited(
          Analytics.track(CaseUseCaseEvent.success('record_police_report')),
        );
        return Right(
          RecordedPoliceReport(
            report: report,
            detail: reloaded.fold((_) => null, (detail) => detail),
          ),
        );
      },
    );
  }

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
