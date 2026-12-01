import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/features/incidents/data/datasources/fake_incident_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

String? _code(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is! Map<String, Object?>) return null;
  return ErrorResponse.fromJson(data).details.errorCode;
}

AdminIncidentCreateRequest _body({DateTime? discoveredAt}) =>
    AdminIncidentCreateRequest(
      title: 'Backup on a public bucket',
      description: 'A backup file was reachable without sign-in.',
      discoveredAt:
          discoveredAt ?? fixtureNow.subtract(const Duration(hours: 1)),
      responsiblePerson: 'Aigerim Admin',
      systems: const ['Mobile API'],
      dataCategories: const ['E-mail'],
      subjectsCountEstimate: 10,
      consequences: null,
    );

void main() {
  late MockSession session;
  late FakeIncidentRemoteDataSource source;

  setUp(() {
    session = MockSession();
    when(
      () => session.currentStaff,
    ).thenReturn(staffOf(AdminStaffRole.admin));
    source = FakeIncidentRemoteDataSource.withClock(() => fixtureNow, session);
  });

  Future<AdminIncidentPageResponse> list({
    String sortKey = 'discovered_at',
    AdminUsersListAccountDeletionsSortingMethod method =
        AdminUsersListAccountDeletionsSortingMethod.desc,
    AdminIncidentStatus? status,
  }) => source.list(
    pageNumber: 1,
    limit: 25,
    sortingMethod: method,
    sortKey: sortKey,
    status: status,
  );

  test('lists the seeded incidents newest discovery first', () async {
    final page = await list();
    expect(page.items.length, 4);
    final times = [for (final item in page.items) item.discoveredAt];
    expect([...times]..sort((a, b) => b.compareTo(a)), times);
  });

  test('sorts by the authority deadline and reverses', () async {
    final asc = await list(
      sortKey: 'authority_due_at',
      method: AdminUsersListAccountDeletionsSortingMethod.asc,
    );
    final desc = await list(sortKey: 'authority_due_at');
    expect(
      [for (final item in asc.items) item.incidentId],
      [for (final item in desc.items.reversed) item.incidentId],
    );
  });

  test('narrows by status', () async {
    final page = await list(status: AdminIncidentStatus.closed);
    expect(page.items.single.incidentId, FakeIncidentRemoteDataSource.closedId);
  });

  test('has an overdue and an alerted incident', () async {
    final page = await list();
    expect(page.items.where((item) => item.isAuthorityOverdue).length, 1);
    final alerted = await source.get(FakeIncidentRemoteDataSource.alertedId);
    expect(alerted.alerted75At, isNotNull);
    expect(alerted.authorityNotifiedAt, isNull);
  });

  test('an unknown sort key is INVALID_SORT_KEY', () async {
    await expectLater(
      list(sortKey: 'title'),
      throwsA(predicate<Object>((e) => _code(e) == 'INVALID_SORT_KEY')),
    );
  });

  test('the deadline is the next working day at the same time (AC11)', () {
    // Tuesday 10:00 -> Wednesday 10:00; Friday 10:00 -> Monday 10:00.
    expect(
      FakeIncidentRemoteDataSource.authorityDue(DateTime.utc(2026, 12, 1, 10)),
      DateTime.utc(2026, 12, 2, 10),
    );
    expect(
      FakeIncidentRemoteDataSource.authorityDue(DateTime.utc(2026, 12, 4, 10)),
      DateTime.utc(2026, 12, 7, 10),
    );
  });

  test('creates an incident that opens with the deadline', () async {
    final discovered = DateTime.utc(2026, 12, 1, 9);
    final created = await source.create(_body(discoveredAt: discovered));
    expect(created.status, AdminIncidentStatus.open);
    expect(created.incidentNumber, 'INC-2026-005');
    expect(created.authorityDueAt, DateTime.utc(2026, 12, 2, 9));
    expect(created.checklist.length, 6);
    expect(created.steps, isEmpty);
    final read = await source.get(created.incidentId);
    expect(read.incidentId, created.incidentId);
    expect((await list()).items.length, 5);
  });

  test('a discovery time in the future is refused', () async {
    await expectLater(
      source.create(
        _body(discoveredAt: fixtureNow.add(const Duration(hours: 1))),
      ),
      throwsA(
        predicate<Object>((e) => _code(e) == 'INCIDENT_DISCOVERED_IN_FUTURE'),
      ),
    );
  });

  test('an unknown incident is INCIDENT_NOT_FOUND', () async {
    await expectLater(
      source.get('00000000-0000-4000-8000-000000000000'),
      throwsA(predicate<Object>((e) => _code(e) == 'INCIDENT_NOT_FOUND')),
    );
  });

  test('moderator and support are forbidden', () async {
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      await expectLater(
        list(),
        throwsA(predicate<Object>((e) => _code(e) == 'FORBIDDEN')),
        reason: role.name,
      );
    }
  });
}
