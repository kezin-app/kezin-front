import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/case_repository.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/police_report_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/record_police_report_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/case_fixtures.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockReports extends Mock implements PoliceReportRepository {}

class _MockCases extends Mock implements CaseRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

PoliceReportRequest _request({
  String reference = '  KUI-2026-4471  ',
  DateTime? reportedAt,
  String? note = '  Called the duty officer.  ',
}) => PoliceReportRequest(
  caseId: 'case-1',
  reference: reference,
  reportedAt: reportedAt ?? DateTime.now().subtract(const Duration(hours: 1)),
  note: note,
);

PoliceReport _report() => PoliceReport(
  id: 'report-1',
  caseId: 'case-1',
  reference: 'KUI-2026-4471',
  reportedAt: fixtureNow,
  recordedBy: moderatorRef,
  recordedAt: fixtureNow,
);

void main() {
  late _MockReports reports;
  late _MockCases cases;
  late _MockSession session;
  late RecordPoliceReportUseCase useCase;

  setUpAll(() => registerFallbackValue(_request()));

  setUp(() {
    reports = _MockReports();
    cases = _MockCases();
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
    when(() => reports.record(any())).thenAnswer((_) async => Right(_report()));
    when(() => cases.getCase(any()))
        .thenAnswer((_) async => Right(caseDetail()));
    useCase = RecordPoliceReportUseCase(reports, cases, session);
  });

  PoliceReportRequest sent() =>
      verify(() => reports.record(captureAny())).captured.single
          as PoliceReportRequest;

  test('the record is sent trimmed and the case is reloaded', () async {
    final result = await useCase(_request());

    final recorded = result.getOrElse(() => throw StateError('failed'));
    expect(recorded.report, _report());
    expect(recorded.detail, isNotNull);
    final request = sent();
    expect(request.reference, 'KUI-2026-4471');
    expect(request.note, 'Called the duty officer.');
    verify(() => cases.getCase('case-1')).called(1);
  });

  test('a blank note is sent as none', () async {
    await useCase(_request(note: '   '));

    expect(sent().note, isNull);
  });

  test('Support is forbidden and makes no request', () async {
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase(_request());

    expect(_code(result), 'FORBIDDEN');
    verifyNever(() => reports.record(any()));
  });

  test('nobody signed in is unauthorized', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(_request());

    expect(result.isLeft(), isTrue);
    verifyNever(() => reports.record(any()));
  });

  test(
    'a blank reference, a future time and a long note are refused',
    () async {
      for (final request in [
        _request(reference: '   '),
        _request(reference: 'x' * 201),
        _request(reportedAt: DateTime.now().add(const Duration(hours: 2))),
        _request(note: 'n' * 1001),
      ]) {
        expect(_code(await useCase(request)), 'VALIDATION_ERROR');
      }
      verifyNever(() => reports.record(any()));
    },
  );

  test(
    'a failure of the server is returned and the case is not read',
    () async {
      when(() => reports.record(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 404,
            errorCode: 'REPORT_CASE_NOT_FOUND',
            details: FailureDetails(statusCode: 404),
          ),
        ),
      );

      final result = await useCase(_request());

      expect(_code(result), 'REPORT_CASE_NOT_FOUND');
      verifyNever(() => cases.getCase(any()));
    },
  );

  test('a failed reload still returns the record without a detail', () async {
    when(() => cases.getCase(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 500,
          errorCode: 'INTERNAL',
          details: FailureDetails(statusCode: 500),
        ),
      ),
    );

    final result = await useCase(_request());

    expect(result.getOrElse(() => throw StateError('failed')).detail, isNull);
  });
}
