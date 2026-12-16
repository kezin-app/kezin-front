import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_moderation/features/staff_alerts/data/datasources/fake_staff_alert_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-${role.name}',
  email: 's@example.test',
  displayName: 'S',
  role: role,
);

void main() {
  late _MockSession session;
  late FakeStaffAlertRemoteDataSource source;

  setUp(() {
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.superAdmin));
    source = FakeStaffAlertRemoteDataSource.withClock(
      () => DateTime.utc(2026, 11, 27, 10),
      session,
    );
  });

  test('lists newest first with the unread count', () async {
    final page = await source.list(pageNumber: 1, limit: 20, unreadOnly: false);
    final times = page.items.map((alert) => alert.createdAt).toList();
    expect([...times]..sort((a, b) => b.compareTo(a)), times);
    expect(page.unreadCount, page.items.where((a) => a.readAt == null).length);
  });

  test(
    'the founder sees the emergency admin alert, a moderator does not',
    () async {
      final founder = await source.list(
        pageNumber: 1,
        limit: 20,
        unreadOnly: false,
      );
      expect(
        founder.items.map((a) => a.alertType),
        contains(AdminStaffAlertType.emergencyAdminActivity),
      );
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.moderator));
      final moderator = await source.list(
        pageNumber: 1,
        limit: 20,
        unreadOnly: false,
      );
      final types = moderator.items.map((a) => a.alertType);
      expect(
        types,
        isNot(contains(AdminStaffAlertType.emergencyAdminActivity)),
      );
      expect(types, isNot(contains(AdminStaffAlertType.dailyUsersThreshold)));
      expect(types, contains(AdminStaffAlertType.caseDeadline80));
    },
  );

  test('marking read lowers the unread count for that member only', () async {
    final before = await source.list(
      pageNumber: 1,
      limit: 20,
      unreadOnly: true,
    );
    final read = await source.markRead(
      FakeStaffAlertRemoteDataSource.deadlineAlertId,
    );
    expect(read.readAt, isNotNull);
    final after = await source.list(pageNumber: 1, limit: 20, unreadOnly: true);
    expect(after.unreadCount, before.unreadCount - 1);
    // Idempotent.
    await source.markRead(FakeStaffAlertRemoteDataSource.deadlineAlertId);
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.admin));
    final other = await source.list(pageNumber: 1, limit: 20, unreadOnly: true);
    expect(
      other.items.map((a) => a.alertId),
      contains(FakeStaffAlertRemoteDataSource.deadlineAlertId),
    );
  });

  test('an unknown alert is ADMIN_STAFF_ALERT_NOT_FOUND', () async {
    await expectLater(
      source.markRead('nope'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          404,
        ),
      ),
    );
  });
}
