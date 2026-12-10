import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_police_reports.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_police_report_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

String? _code(Object? error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is! Map<String, Object?>) return null;
  final details = data['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

void main() {
  final now = DateTime.utc(2026, 11, 29, 12);
  late FakePoliceReports reports;
  late FakeCaseRemoteDataSource cases;
  late FakePoliceReportRemoteDataSource source;

  AdminReportPoliceReportRequest request({
    String ref = 'KUI-2026-4471',
    DateTime? reportedAt,
  }) => AdminReportPoliceReportRequest(
    policeReportRef: ref,
    reportedAt: reportedAt ?? now.subtract(const Duration(hours: 1)),
    note: 'Called the duty officer.',
  );

  setUp(() {
    reports = FakePoliceReports();
    cases = FakeCaseRemoteDataSource.withClock(() => now, police: reports);
    source = FakePoliceReportRemoteDataSource.withClock(
      cases,
      reports,
      () => now,
      null,
    );
  });

  test('the record shows in the case, with who and when', () async {
    final seeded = await cases.getCase('case-C-2026-0412');
    expect(seeded.policeReports, isEmpty);

    final record = await source.record(
      caseId: 'case-C-2026-0412',
      body: request(),
    );

    expect(record.recordedAt, now);
    expect(record.recordedBy.displayName, 'Moderator');
    final opened = await cases.getCase('case-C-2026-0412');
    expect(opened.policeReports.single.policeReportId, record.policeReportId);
    expect(opened.policeReports.single.policeReportRef, 'KUI-2026-4471');
  });

  test('records are kept in order and never replaced', () async {
    await source.record(
      caseId: 'case-C-2026-0412',
      body: request(ref: 'A-1'),
    );
    await source.record(
      caseId: 'case-C-2026-0412',
      body: request(ref: 'A-2'),
    );

    final refs = (await cases.getCase('case-C-2026-0412')).policeReports.map(
      (report) => report.policeReportRef,
    );
    expect(refs, ['A-1', 'A-2']);
  });

  test('an unknown case is REPORT_CASE_NOT_FOUND', () async {
    Object? error;
    try {
      await source.record(caseId: 'missing', body: request());
    } on Object catch (caught) {
      error = caught;
    }

    expect(_code(error), 'REPORT_CASE_NOT_FOUND');
    expect(reports.of('missing'), isEmpty);
  });

  test('a blank reference or a time in the future is refused', () async {
    for (final body in [
      request(ref: '  '),
      request(reportedAt: now.add(const Duration(days: 1))),
    ]) {
      Object? error;
      try {
        await source.record(caseId: 'case-C-2026-0412', body: body);
      } on Object catch (caught) {
        error = caught;
      }
      expect(_code(error), 'VALIDATION_ERROR');
    }
    expect(reports.of('case-C-2026-0412'), isEmpty);
  });
}
