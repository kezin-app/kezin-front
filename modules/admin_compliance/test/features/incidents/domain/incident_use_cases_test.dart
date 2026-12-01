import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_incident_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/list_incidents_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/register_incident_use_case.dart';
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

void main() {
  late _MockRepository repository;
  late MockSession session;
  late ListIncidentsUseCase list;
  late GetIncidentUseCase get;
  late RegisterIncidentUseCase register;

  setUpAll(() {
    registerFallbackValue(const IncidentListQuery());
    registerFallbackValue(registerRequest());
  });

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(
      () => session.currentStaff,
    ).thenReturn(staffOf(AdminStaffRole.admin));
    when(() => repository.list(any())).thenAnswer(
      (_) async => Right(pageOf([incidentSummary()])),
    );
    when(() => repository.get(any())).thenAnswer(
      (_) async => Right(incident()),
    );
    when(() => repository.create(any())).thenAnswer(
      (_) async => Right(incident()),
    );
    list = ListIncidentsUseCase(repository, session);
    get = GetIncidentUseCase(repository, session);
    register = RegisterIncidentUseCase.withClock(
      repository,
      session,
      () => fixtureNow,
    );
  });

  group('roles', () {
    for (final role in [AdminStaffRole.superAdmin, AdminStaffRole.admin]) {
      test('${role.name} lists, reads and registers', () async {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        expect((await list(const IncidentListQuery())).isRight(), isTrue);
        expect((await get('id')).isRight(), isTrue);
        expect((await register(registerRequest())).isRight(), isTrue);
      });
    }

    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      test('${role.name} makes no request and is forbidden', () async {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        final results = [
          await list(const IncidentListQuery()),
          await get('id'),
          await register(registerRequest()),
        ];
        for (final result in results) {
          expect(_code(result), 'FORBIDDEN');
        }
        verifyZeroInteractions(repository);
      });
    }

    test('nobody signed in is unauthorized', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result = await list(const IncidentListQuery());
      expect(result.swap().toOption().toNullable(), isA<UnauthorizedFailure>());
      verifyZeroInteractions(repository);
    });
  });

  group('ListIncidentsUseCase', () {
    test('passes the sort, the status and a page of at least one', () async {
      await list(
        const IncidentListQuery(
          page: 0,
          status: IncidentStatus.open,
          sortKey: IncidentSortKey.authorityDueAt,
          ascending: true,
        ),
      );
      final query =
          verify(() => repository.list(captureAny())).captured.single
              as IncidentListQuery;
      expect(query.page, 1);
      expect(query.status, IncidentStatus.open);
      expect(query.sortKey, IncidentSortKey.authorityDueAt);
      expect(query.ascending, isTrue);
    });
  });

  group('RegisterIncidentUseCase', () {
    Future<Either<Failure, Incident>> run(RegisterIncidentRequest request) =>
        register(request);

    test('sends trimmed texts and drops empty list items', () async {
      await run(
        registerRequest(
          title: '  Backup on a public bucket  ',
          responsible: ' Aigerim ',
          systems: const [' Mobile API ', '  '],
          categories: const ['', ' E-mail '],
          consequences: '   ',
        ),
      );
      final sent =
          verify(() => repository.create(captureAny())).captured.single
              as RegisterIncidentRequest;
      expect(sent.title, 'Backup on a public bucket');
      expect(sent.responsiblePerson, 'Aigerim');
      expect(sent.systems, ['Mobile API']);
      expect(sent.dataCategories, ['E-mail']);
      expect(sent.consequences, isNull);
    });

    final invalid = <String, RegisterIncidentRequest>{
      'a short title': registerRequest(title: 'ab'),
      'a long title': registerRequest(title: 'a' * 201),
      'a short description': registerRequest(description: 'too short'),
      'a short responsible person': registerRequest(responsible: 'A'),
      'no system': registerRequest(systems: const []),
      'a blank system': registerRequest(systems: const ['  ']),
      'a long system': registerRequest(systems: ['s' * 101]),
      'a long category': registerRequest(categories: ['c' * 101]),
      'a negative count': registerRequest(subjects: -1),
      'long consequences': registerRequest(consequences: 'x' * 4001),
    };
    for (final MapEntry(key: name, value: request) in invalid.entries) {
      test('refuses $name before any request', () async {
        final result = await run(request);
        expect(_code(result), 'VALIDATION_ERROR');
        verifyNever(() => repository.create(any()));
      });
    }

    test('refuses a discovery time in the future before any request', () async {
      final result = await run(
        registerRequest(
          discoveredAt: fixtureNow.add(const Duration(minutes: 1)),
        ),
      );
      expect(_code(result), 'INCIDENT_DISCOVERED_IN_FUTURE');
      verifyNever(() => repository.create(any()));
    });

    test('accepts the discovery time of now', () async {
      final result = await run(registerRequest(discoveredAt: fixtureNow));
      expect(result.isRight(), isTrue);
    });

    test('keeps the server failure', () async {
      when(() => repository.create(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 422,
            errorCode: 'INCIDENT_DISCOVERED_IN_FUTURE',
            details: FailureDetails(statusCode: 422),
          ),
        ),
      );
      expect(
        _code(await run(registerRequest())),
        'INCIDENT_DISCOVERED_IN_FUTURE',
      );
    });
  });

  test('LogPage of the list keeps its totals', () async {
    final page = (await list(const IncidentListQuery()))
        .toOption()
        .toNullable();
    expect(page, isA<LogPage<IncidentSummary>>());
    expect(page?.items.single.number, 'INC-2026-011');
  });
}
