import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/close_incident_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/incident_fixtures.dart';
import '../../../helpers/log_fixtures.dart';

class _MockRepository extends Mock implements IncidentRepository {}

String? _code(Either<Failure, Object?> result) {
  final failure = result.swap().toOption().toNullable();
  return failure is AdminApiFailure ? failure.errorCode : null;
}

const _id = '10000000-0000-4000-8000-000000000011';

CloseIncidentParams _params({
  IncidentClassification classification =
      IncidentClassification.personalDataBreach,
  String rootCause = 'A leaked access key',
  String fix = 'Rotated the key',
  String? justification,
}) => CloseIncidentParams(
  incidentId: _id,
  classification: classification,
  request: CloseIncidentRequest(
    rootCause: rootCause,
    fix: fix,
    notBreachJustification: justification,
  ),
);

void main() {
  late _MockRepository repository;
  late MockSession session;
  late CloseIncidentUseCase close;

  setUpAll(
    () => registerFallbackValue(
      const CloseIncidentRequest(rootCause: 'abcde', fix: 'abcde'),
    ),
  );

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    when(
      () => repository.close(any(), any()),
    ).thenAnswer((_) async => Right(incident()));
    close = CloseIncidentUseCase(repository, session);
  });

  CloseIncidentRequest sent() =>
      verify(() => repository.close(_id, captureAny())).captured.single
          as CloseIncidentRequest;

  test('only super admin and admin close', () async {
    for (final role in [AdminStaffRole.superAdmin, AdminStaffRole.admin]) {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      expect((await close(_params())).isRight(), isTrue, reason: role.name);
    }
    clearInteractions(repository);
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      expect(_code(await close(_params())), 'FORBIDDEN', reason: role.name);
    }
    verifyZeroInteractions(repository);
  });

  test('a breach closes with a trimmed root cause and fix only', () async {
    await close(
      _params(
        rootCause: '  A leaked access key  ',
        fix: ' Rotated the key ',
        justification: 'ignored for a breach',
      ),
    );
    final request = sent();
    expect(request.rootCause, 'A leaked access key');
    expect(request.fix, 'Rotated the key');
    expect(request.notBreachJustification, isNull);
  });

  test('not a breach closes with its justification', () async {
    await close(
      _params(
        classification: IncidentClassification.notPersonalDataBreach,
        justification: '  No personal data was stored there  ',
      ),
    );
    expect(sent().notBreachJustification, 'No personal data was stored there');
  });

  test('refuses before any request what the server would refuse', () async {
    final invalid = [
      _params(rootCause: 'abcd'),
      _params(fix: '    '),
      _params(rootCause: 'x' * 4001),
      _params(fix: 'x' * 4001),
      _params(classification: IncidentClassification.notPersonalDataBreach),
      _params(
        classification: IncidentClassification.notPersonalDataBreach,
        justification: 'tiny',
      ),
    ];
    for (final params in invalid) {
      expect(_code(await close(params)), 'VALIDATION_ERROR');
    }
    verifyNever(() => repository.close(any(), any()));
  });

  test('keeps the incomplete and closed failures of the server', () async {
    for (final code in ['INCIDENT_STEPS_INCOMPLETE', 'INCIDENT_CLOSED']) {
      when(() => repository.close(any(), any())).thenAnswer(
        (_) async => Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 409,
            errorCode: code,
            details: const FailureDetails(statusCode: 409),
          ),
        ),
      );
      expect(_code(await close(_params())), code);
    }
  });

  group('Incident.stepsMissingToClose', () {
    test('an unassessed incident needs its assessment', () {
      expect(incident(checklist: checklist()).stepsMissingToClose, [
        IncidentStepKind.assess,
      ]);
    });

    test('a breach needs both notices and the remediation', () {
      final value = incident(
        summary: incidentSummary(
          classification: IncidentClassification.personalDataBreach,
        ),
        checklist: checklist(done: 3),
      );
      expect(value.stepsMissingToClose, [
        IncidentStepKind.notifyUsers,
        IncidentStepKind.remediate,
      ]);
      expect(
        incident(
          summary: incidentSummary(
            classification: IncidentClassification.personalDataBreach,
          ),
          checklist: checklist(done: 5),
        ).stepsMissingToClose,
        isEmpty,
      );
    });

    test('not a breach needs no notification', () {
      expect(
        incident(
          summary: incidentSummary(
            classification: IncidentClassification.notPersonalDataBreach,
          ),
          checklist: checklist(done: 2),
        ).stepsMissingToClose,
        isEmpty,
      );
    });
  });
}
