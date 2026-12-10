import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_compliance/features/incidents/data/datasources/fake_incident_remote_data_source.dart';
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
  stepTests();
  closeTests();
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

AdminIncidentStepCreateRequest _step(
  AdminIncidentStepCreateRequestKind kind, {
  String? note,
  AdminIncidentClassification? classification,
}) => AdminIncidentStepCreateRequest(
  kind: kind,
  doneAt: DateTime.utc(2026, 12, 1, 9),
  note: note,
  evidenceRef: 'TICKET-1',
  classification: classification,
);

AdminIncidentUserNoticeRequest _userNotice({
  AdminIncidentUserNoticeRequestAudience audience =
      AdminIncidentUserNoticeRequestAudience.allActiveUsers,
  List<String> ids = const [],
  List<AdminIncidentUserNoticeRequestChannelsItem> channels = const [
    AdminIncidentUserNoticeRequestChannelsItem.inApp,
    AdminIncidentUserNoticeRequestChannelsItem.push,
  ],
  String ru = 'ru',
}) => AdminIncidentUserNoticeRequest(
  audience: audience,
  userIds: ids,
  channels: channels,
  texts: AdminIncidentNoticeTexts(ru: ru, kk: 'kk', en: 'en'),
);

void stepTests() {
  late MockSession session;
  late FakeIncidentRemoteDataSource source;

  setUp(() {
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    source = FakeIncidentRemoteDataSource.withClock(() => fixtureNow, session);
  });

  Future<String> fresh() async => (await source.create(_body())).incidentId;

  group('steps', () {
    test('a step moves the status forward and checks the item', () async {
      final id = await fresh();
      final contained = await source.recordStep(
        id,
        _step(AdminIncidentStepCreateRequestKind.contain),
      );
      expect(contained.status, AdminIncidentStatus.contained);
      expect(contained.steps.single.kind, AdminIncidentStepKind.contain);
      expect(contained.steps.single.evidenceRef, 'TICKET-1');
      expect(
        contained.checklist
            .where((item) => item.done)
            .map((item) => item.kind.toJson()),
        ['contain'],
      );
    });

    test(
      'a step out of order or twice is INCIDENT_STEP_ORDER_INVALID',
      () async {
        final id = await fresh();
        await expectLater(
          source.recordStep(
            id,
            _step(
              AdminIncidentStepCreateRequestKind.assess,
              classification: AdminIncidentClassification.personalDataBreach,
            ),
          ),
          throwsA(
            predicate<Object>((e) => _code(e) == 'INCIDENT_STEP_ORDER_INVALID'),
          ),
        );
        await source.recordStep(
          id,
          _step(AdminIncidentStepCreateRequestKind.contain),
        );
        await expectLater(
          source.recordStep(
            id,
            _step(AdminIncidentStepCreateRequestKind.contain),
          ),
          throwsA(
            predicate<Object>((e) => _code(e) == 'INCIDENT_STEP_ORDER_INVALID'),
          ),
        );
      },
    );

    test('assess needs a classification', () async {
      final id = await fresh();
      await source.recordStep(
        id,
        _step(AdminIncidentStepCreateRequestKind.contain),
      );
      await expectLater(
        source.recordStep(
          id,
          _step(AdminIncidentStepCreateRequestKind.assess),
        ),
        throwsA(
          predicate<Object>(
            (e) => _code(e) == 'INCIDENT_CLASSIFICATION_REQUIRED',
          ),
        ),
      );
      final assessed = await source.recordStep(
        id,
        _step(
          AdminIncidentStepCreateRequestKind.assess,
          classification: AdminIncidentClassification.personalDataBreach,
        ),
      );
      expect(
        assessed.classification,
        AdminIncidentClassification.personalDataBreach,
      );
    });

    test('a note is appended and earlier entries stay as they were', () async {
      final id = await fresh();
      final first = await source.recordStep(
        id,
        _step(AdminIncidentStepCreateRequestKind.contain, note: 'First'),
      );
      final noted = await source.recordStep(
        id,
        _step(AdminIncidentStepCreateRequestKind.note, note: 'Correction'),
      );
      expect(noted.steps.length, 2);
      expect(noted.steps.first.stepId, first.steps.first.stepId);
      expect(noted.steps.first.note, 'First');
      expect(noted.steps.last.kind, AdminIncidentStepKind.note);
      expect(noted.status, first.status);
      expect(noted.checklist.where((item) => item.done).length, 1);
    });

    test('the authority notice is prefilled in Russian and Kazakh', () async {
      final id = await fresh();
      final notice = await source.authorityNotice(id);
      expect(notice.texts.ru, contains('INC-2026-005'));
      expect(notice.texts.kk, contains('INC-2026-005'));
      expect(notice.operatorName, '[FOUNDER FULL NAME]');
    });

    test(
      'users are notified after the earlier steps and the step is recorded',
      () async {
        final id = await fresh();
        await expectLater(
          source.notifyUsers(id, _userNotice()),
          throwsA(
            predicate<Object>((e) => _code(e) == 'INCIDENT_STEP_ORDER_INVALID'),
          ),
        );
        await source.recordStep(
          id,
          _step(AdminIncidentStepCreateRequestKind.contain),
        );
        await source.recordStep(
          id,
          _step(
            AdminIncidentStepCreateRequestKind.assess,
            classification: AdminIncidentClassification.personalDataBreach,
          ),
        );
        await source.recordStep(
          id,
          _step(AdminIncidentStepCreateRequestKind.notifyAuthority),
        );
        final notified = await source.notifyUsers(
          id,
          _userNotice(
            channels: const [
              AdminIncidentUserNoticeRequestChannelsItem.inApp,
              AdminIncidentUserNoticeRequestChannelsItem.push,
              AdminIncidentUserNoticeRequestChannelsItem.sms,
            ],
          ),
        );
        expect(notified.status, AdminIncidentStatus.usersNotified);
        expect(notified.usersNotifiedAt, isNotNull);
        expect(notified.steps.last.kind, AdminIncidentStepKind.notifyUsers);
        final sent = notified.userNotices.single;
        expect(
          sent.recipientsCount,
          FakeIncidentRemoteDataSource.allActiveUsers,
        );
        expect(sent.channels.length, 3);
      },
    );

    test(
      'a missing text and a listed notice without users are refused',
      () async {
        final id = await fresh();
        await expectLater(
          source.notifyUsers(id, _userNotice(ru: ' ')),
          throwsA(
            predicate<Object>(
              (e) => _code(e) == 'INCIDENT_NOTICE_TEXT_MISSING',
            ),
          ),
        );
        await expectLater(
          source.notifyUsers(
            id,
            _userNotice(
              audience: AdminIncidentUserNoticeRequestAudience.listedUsers,
            ),
          ),
          throwsA(predicate<Object>((e) => _code(e) == 'VALIDATION_ERROR')),
        );
      },
    );

    test(
      'an incident assessed as not a breach needs no notifications',
      () async {
        final id = await fresh();
        await source.recordStep(
          id,
          _step(AdminIncidentStepCreateRequestKind.contain),
        );
        await source.recordStep(
          id,
          _step(
            AdminIncidentStepCreateRequestKind.assess,
            classification: AdminIncidentClassification.notPersonalDataBreach,
          ),
        );
        final remediated = await source.recordStep(
          id,
          _step(AdminIncidentStepCreateRequestKind.remediate),
        );
        expect(remediated.status, AdminIncidentStatus.remediated);
      },
    );

    test('a closed incident refuses steps and notices', () async {
      await expectLater(
        source.recordStep(
          FakeIncidentRemoteDataSource.closedId,
          _step(AdminIncidentStepCreateRequestKind.note, note: 'x'),
        ),
        throwsA(predicate<Object>((e) => _code(e) == 'INCIDENT_CLOSED')),
      );
      await expectLater(
        source.notifyUsers(
          FakeIncidentRemoteDataSource.closedId,
          _userNotice(),
        ),
        throwsA(predicate<Object>((e) => _code(e) == 'INCIDENT_CLOSED')),
      );
    });

    test('an unknown incident is INCIDENT_NOT_FOUND', () async {
      await expectLater(
        source.authorityNotice('00000000-0000-4000-8000-000000000000'),
        throwsA(predicate<Object>((e) => _code(e) == 'INCIDENT_NOT_FOUND')),
      );
    });
  });
}

void closeTests() {
  late MockSession session;
  late FakeIncidentRemoteDataSource source;

  setUp(() {
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    source = FakeIncidentRemoteDataSource.withClock(() => fixtureNow, session);
  });

  const closeBody = AdminIncidentCloseRequest(
    rootCause: 'A leaked access key',
    fix: 'Rotated the key',
    notBreachJustification: null,
  );

  Future<String> through(
    AdminIncidentClassification classification, {
    required List<AdminIncidentStepCreateRequestKind> then,
  }) async {
    final id = (await source.create(_body())).incidentId;
    await source.recordStep(
      id,
      _step(AdminIncidentStepCreateRequestKind.contain),
    );
    await source.recordStep(
      id,
      _step(
        AdminIncidentStepCreateRequestKind.assess,
        classification: classification,
      ),
    );
    for (final kind in then) {
      await source.recordStep(id, _step(kind));
    }
    return id;
  }

  group('close', () {
    test('a breach closes after both notices and the remediation', () async {
      final id = await through(
        AdminIncidentClassification.personalDataBreach,
        then: const [AdminIncidentStepCreateRequestKind.notifyAuthority],
      );
      await source.notifyUsers(id, _userNotice());
      await source.recordStep(
        id,
        _step(AdminIncidentStepCreateRequestKind.remediate),
      );
      final closed = await source.close(id, closeBody);
      expect(closed.status, AdminIncidentStatus.closed);
      expect(closed.closedAt, isNotNull);
      expect(closed.closedBy, isNotNull);
      expect(closed.rootCause, 'A leaked access key');
      expect(closed.fix, 'Rotated the key');
      expect(closed.notBreachJustification, isNull);
    });

    test('steps missing is INCIDENT_STEPS_INCOMPLETE', () async {
      final id = await through(
        AdminIncidentClassification.personalDataBreach,
        then: const [AdminIncidentStepCreateRequestKind.notifyAuthority],
      );
      await expectLater(
        source.close(id, closeBody),
        throwsA(
          predicate<Object>((e) => _code(e) == 'INCIDENT_STEPS_INCOMPLETE'),
        ),
      );
      final unassessed = (await source.create(_body())).incidentId;
      await expectLater(
        source.close(unassessed, closeBody),
        throwsA(
          predicate<Object>((e) => _code(e) == 'INCIDENT_STEPS_INCOMPLETE'),
        ),
      );
    });

    test(
      'not a breach closes with its justification and no notification',
      () async {
        final id = await through(
          AdminIncidentClassification.notPersonalDataBreach,
          then: const [],
        );
        await expectLater(
          source.close(id, closeBody),
          throwsA(predicate<Object>((e) => _code(e) == 'VALIDATION_ERROR')),
        );
        final closed = await source.close(
          id,
          const AdminIncidentCloseRequest(
            rootCause: 'A test export',
            fix: 'Deleted the export',
            notBreachJustification: 'Only synthetic data was in it',
          ),
        );
        expect(closed.status, AdminIncidentStatus.closed);
        expect(closed.authorityNotifiedAt, isNull);
        expect(closed.notBreachJustification, 'Only synthetic data was in it');
      },
    );

    test('a closed incident cannot be closed or changed again', () async {
      final id = await through(
        AdminIncidentClassification.notPersonalDataBreach,
        then: const [],
      );
      await source.close(
        id,
        const AdminIncidentCloseRequest(
          rootCause: 'A test export',
          fix: 'Deleted the export',
          notBreachJustification: 'Only synthetic data was in it',
        ),
      );
      await expectLater(
        source.close(id, closeBody),
        throwsA(predicate<Object>((e) => _code(e) == 'INCIDENT_CLOSED')),
      );
      await expectLater(
        source.recordStep(
          id,
          _step(AdminIncidentStepCreateRequestKind.note, note: 'late'),
        ),
        throwsA(predicate<Object>((e) => _code(e) == 'INCIDENT_CLOSED')),
      );
      final read = await source.get(id);
      expect(read.status, AdminIncidentStatus.closed);
    });
  });
}
