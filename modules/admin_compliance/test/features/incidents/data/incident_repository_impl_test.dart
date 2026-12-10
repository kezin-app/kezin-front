import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/incidents/data/repositories/incident_repository_impl.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_test_support/src/admin_compliance/features/incidents/data/datasources/fake_incident_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/incident_fixtures.dart';
import '../../../helpers/log_fixtures.dart';

void main() {
  late MockSession session;
  late IncidentRepositoryImpl repository;

  setUp(() {
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    repository = IncidentRepositoryImpl(
      FakeIncidentRemoteDataSource.withClock(() => fixtureNow, session),
    );
  });

  test('maps a page of the list to entities', () async {
    final page = (await repository.list(
      const IncidentListQuery(status: IncidentStatus.open),
    )).toOption().toNullable();
    final overdue = page?.items.single;
    expect(overdue?.incidentId, FakeIncidentRemoteDataSource.overdueId);
    expect(overdue?.number, 'INC-2026-004');
    expect(overdue?.status, IncidentStatus.open);
    expect(overdue?.isAuthorityOverdue, isTrue);
    expect(page?.totalItems, 1);
  });

  test('sorts ascending by the deadline when asked', () async {
    final page = (await repository.list(
      const IncidentListQuery(
        sortKey: IncidentSortKey.authorityDueAt,
        ascending: true,
      ),
    )).toOption().toNullable();
    final due = [
      for (final item in page?.items ?? <IncidentSummary>[])
        item.authorityDueAt,
    ];
    expect([...due]..sort(), due);
  });

  test('registers an incident and reads it back with its checklist', () async {
    final created = (await repository.create(
      registerRequest(discoveredAt: DateTime.utc(2026, 12, 1, 9)),
    )).toOption().toNullable();
    expect(created?.summary.status, IncidentStatus.open);
    expect(created?.summary.authorityDueAt, DateTime.utc(2026, 12, 2, 9));
    expect(created?.checklist.length, 6);
    expect(
      created?.checklist.map((item) => item.kind),
      IncidentStepKind.checklist,
    );
    final read = (await repository.get(
      created?.incidentId ?? '',
    )).toOption().toNullable();
    expect(read, created);
  });

  test('a server error becomes a failure with its code', () async {
    final result = await repository.get('missing');
    final failure = result.swap().toOption().toNullable();
    expect(failure, isA<AdminApiFailure>());
    expect(
      failure is AdminApiFailure ? failure.errorCode : null,
      'INCIDENT_NOT_FOUND',
    );
  });
}
