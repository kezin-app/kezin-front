// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/police_report_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_police_reports.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for `admin_reports_record_police_report` until the
/// reports backend exists. It plays the server: it finds the case
/// (`REPORT_CASE_NOT_FOUND`) and keeps the record in [FakePoliceReports], so
/// the fake case lists it. A record is never changed or removed (BRQ-13 A9,
/// R6).
class FakePoliceReportRemoteDataSource implements PoliceReportRemoteDataSource {
  FakePoliceReportRemoteDataSource(
    CaseRemoteDataSource cases,
    FakePoliceReports reports,
    AdminStaffSessionContract session,
  ) : this.withClock(
        cases,
        reports,
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakePoliceReportRemoteDataSource.withClock(
    this._cases,
    this._reports,
    this._now,
    this._session, {
    this.delay = Duration.zero,
  });

  final CaseRemoteDataSource _cases;
  final FakePoliceReports _reports;
  final DateTime Function() _now;
  final AdminStaffSessionContract? _session;
  final Duration delay;

  static const _staffFallback = AdminReportStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
    role: StaffRole.moderator,
  );

  static int _counter = 0;

  static const recordOp = 'moderation_police_report.record';

  @override
  Future<AdminReportPoliceReport> record({
    required String caseId,
    required AdminReportPoliceReportRequest body,
  }) async {
    await FakeCallControl.instance.enter(recordOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    // Throws the 404 of an unknown case.
    await _cases.getCase(caseId);
    final now = _now().toUtc();
    if (body.policeReportRef.trim().isEmpty || body.reportedAt.isAfter(now)) {
      throw fakeAdminApiError(
        path: '/v1/admin/reports/cases/{id}/police-reports',
        method: 'POST',
        statusCode: 422,
        errorCode: 'VALIDATION_ERROR',
      );
    }
    final staff = _session?.currentStaff;
    final report = AdminReportPoliceReport(
      policeReportId:
          'fake-police-report-${now.microsecondsSinceEpoch}-'
          '${_counter++}',
      caseId: caseId,
      policeReportRef: body.policeReportRef,
      reportedAt: body.reportedAt,
      note: body.note,
      recordedBy: staff == null
          ? _staffFallback
          : AdminReportStaffRef(
              userId: staff.userId,
              displayName: staff.displayName,
              role: switch (staff.role) {
                AdminStaffRole.superAdmin => StaffRole.superAdmin,
                AdminStaffRole.admin => StaffRole.admin,
                AdminStaffRole.moderator => StaffRole.moderator,
                AdminStaffRole.support => StaffRole.support,
              },
            ),
      recordedAt: now,
    );
    _reports.add(report);
    return report;
  }
}
