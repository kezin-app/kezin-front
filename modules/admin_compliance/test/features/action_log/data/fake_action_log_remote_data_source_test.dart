import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_compliance/common/data/fakes/fake_log_seed.dart';
import 'package:admin_test_support/src/admin_compliance/features/action_log/data/datasources/fake_action_log_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

void main() {
  late MockSession session;
  late FakeActionLogRemoteDataSource source;

  setUp(() {
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    source = FakeActionLogRemoteDataSource.withClock(
      () => fixtureNow,
      session,
    );
  });

  Future<AdminAuditActionEntryPageResponse> list({
    int page = 1,
    String? actorId,
    bool? isEmergency,
    String? caseId,
    String? from,
    String? to,
    String? action,
  }) => source.list(
    pageNumber: page,
    limit: 25,
    actorId: actorId,
    isEmergency: isEmergency,
    caseId: caseId,
    from: from,
    to: to,
    action: action,
  );

  test('lists newest first, 25 to a page', () async {
    final first = await list();
    expect(first.items, hasLength(25));
    expect(first.pagination.totalItems, 60);
    expect(first.pagination.totalPages, 3);
    final times = first.items.map((entry) => entry.occurredAt).toList();
    expect([...times]..sort((a, b) => b.compareTo(a)), times);
    final last = await list(page: 3);
    expect(last.items, hasLength(10));
  });

  test('the emergency filter lists only the emergency admin account', () async {
    final page = await list(isEmergency: true);
    expect(page.items, isNotEmpty);
    expect(
      page.items.every(
        (entry) => entry.actor.userId == FakeLogSeed.emergencyId,
      ),
      isTrue,
    );
    expect(page.items.every((entry) => entry.actor.isEmergency), isTrue);
  });

  test('narrows by actor, case, action and time', () async {
    final byActor = await list(actorId: FakeLogSeed.moderatorId);
    expect(
      byActor.items.every(
        (entry) => entry.actor.userId == FakeLogSeed.moderatorId,
      ),
      isTrue,
    );
    final byCase = await list(caseId: FakeLogSeed.caseId);
    expect(byCase.items.every((e) => e.caseId == FakeLogSeed.caseId), isTrue);
    const code = 'legal_documents.version.announced';
    final byAction = await list(action: code);
    expect(byAction.items, isNotEmpty);
    expect(byAction.items.every((e) => e.action == code), isTrue);
    final recent = await list(
      from: fixtureNow.subtract(const Duration(hours: 10)).toIso8601String(),
    );
    expect(recent.items.length, lessThan(5));
  });

  test('reads one entry with its chain hash; an unknown one is 404', () async {
    final entry = await source.get(
      FakeActionLogRemoteDataSource.emergencyEntryId,
    );
    expect(entry.entryHash, hasLength(64));
    expect(entry.actor.isEmergency, isTrue);
    await expectLater(
      source.get('00000000-0000-4000-8000-ffffffffffff'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          404,
        ),
      ),
    );
  });

  test('support is 403 and nobody signed in is 401', () async {
    when(() => session.currentStaff)
        .thenReturn(staffOf(AdminStaffRole.support));
    await expectLater(
      list(),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          403,
        ),
      ),
    );
    when(() => session.currentStaff).thenReturn(null);
    await expectLater(
      list(),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
  });
}
