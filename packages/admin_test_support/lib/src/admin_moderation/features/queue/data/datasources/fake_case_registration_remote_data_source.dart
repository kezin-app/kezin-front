// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/data/datasources/case_registration_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_registered_cases.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_report_seed.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for `admin_reports_register_case` until the reports
/// backend exists. It plays the server: it refuses a guest complaint
/// without an address (`VALIDATION_ERROR`), a receipt time in the future
/// (`VALIDATION_ERROR`), a category outside R1 to R17
/// (`REPORT_CATEGORY_NOT_ALLOWED`), a target that is not the platform
/// without an id (`REPORT_TARGET_ID_REQUIRED`) and the target id
/// [unknownTargetId] (`REPORT_TARGET_NOT_FOUND`), then stores the case in
/// [FakeRegisteredCases], so the queue lists it and the case opens. The
/// legal deadline is the receipt time plus 20 calendar days (BRQ-13 4.3,
/// §5; Q-ADMIN-REPORTS-1); a staff case is received now and has no reporter
/// reply (D-21).
class FakeCaseRegistrationRemoteDataSource
    implements CaseRegistrationRemoteDataSource {
  FakeCaseRegistrationRemoteDataSource(FakeRegisteredCases registered)
    : this.withClock(
        registered,
        DateTime.now,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeCaseRegistrationRemoteDataSource.withClock(
    this._registered,
    this._now, {
    this.delay = Duration.zero,
  });

  /// The target id the fake server does not know.
  static const unknownTargetId = '00000000-0000-0000-0000-000000000000';

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const registerOp = 'moderation_queue.register_case';

  static const _path = '/v1/admin/reports/cases';
  static const _legalDays = 20;
  static final _category = RegExp(r'^r([1-9]|1[0-7])$');

  final FakeRegisteredCases _registered;
  final DateTime Function() _now;
  final Duration delay;

  @override
  Future<AdminReportCaseRegisteredResponse> register(
    AdminReportCaseRegisterRequest body,
  ) async {
    await FakeCallControl.instance.enter(registerOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final now = _now().toUtc();
    final isGuest =
        body.kind == AdminReportCaseRegisterRequestKind.guestComplaint;
    final email = body.reporterEmail;
    if (isGuest && (email == null || email.trim().isEmpty)) {
      throw _error(422, 'VALIDATION_ERROR');
    }
    if (body.receivedAt.isAfter(now)) throw _error(422, 'VALIDATION_ERROR');
    if (!_category.hasMatch(body.category.value)) {
      throw _error(422, 'REPORT_CATEGORY_NOT_ALLOWED');
    }
    final targetId = body.targetId;
    if (body.targetType != AdminReportTargetType.platform &&
        (targetId == null || targetId.isEmpty)) {
      throw _error(422, 'REPORT_TARGET_ID_REQUIRED');
    }
    if (targetId == unknownTargetId) {
      throw _error(404, 'REPORT_TARGET_NOT_FOUND');
    }
    final number = _registered.nextNumber();
    final caseId = 'case-$number';
    final createdAt = isGuest ? body.receivedAt.toUtc() : now;
    final dueAt = createdAt.add(const Duration(days: _legalDays));
    _registered.add(
      FakeRegisteredCase(
        item: AdminReportQueueItem(
          reviewReasons: const [],
          itemKind: AdminReportQueueItemKind.case2,
          caseId: caseId,
          caseGroupId: null,
          caseNumber: number,
          caseKind: isGuest
              ? AdminReportCaseKind.guestComplaint
              : AdminReportCaseKind.staffReport,
          title: _title(body),
          targetType: body.targetType,
          category: body.category,
          severity: null,
          status: AdminReportCaseStatus.received,
          reportsCount: 1,
          deadlines: FakeReportSeed.deadlinesFor(
            now,
            createdAt: createdAt,
            legalDueAt: dueAt,
          ),
          assignee: null,
        ),
        description: body.description,
        reporterEmail: isGuest ? email : null,
        targetId: targetId,
      ),
    );
    return AdminReportCaseRegisteredResponse(
      caseId: caseId,
      caseNumber: number,
      dueAt: dueAt,
    );
  }

  static String _title(AdminReportCaseRegisterRequest body) {
    final id = body.targetId;
    final what = body.targetType.value;
    return id == null ? 'Platform' : '$what $id';
  }

  DioException _error(int status, String code) => fakeAdminApiError(
    path: _path,
    method: 'POST',
    statusCode: status,
    errorCode: code,
  );
}
