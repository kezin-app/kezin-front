import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_compliance/features/access_log/data/datasources/fake_access_log_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

void main() {
  late MockSession session;
  late FakeAccessLogRemoteDataSource source;

  setUp(() {
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    source = FakeAccessLogRemoteDataSource.withClock(
      () => fixtureNow,
      session,
    );
  });

  Future<AdminAuditAccessEntryPageResponse> list({
    AdminAuditAccessKind? kind,
    int page = 1,
  }) => source.list(pageNumber: page, limit: 25, accessKind: kind);

  test('lists newest first and filters by kind', () async {
    final all = await list();
    expect(all.items.length, 25);
    final times = all.items.map((entry) => entry.occurredAt).toList();
    expect([...times]..sort((a, b) => b.compareTo(a)), times);
    final exports = await list(kind: AdminAuditAccessKind.dataExport);
    expect(
      exports.items.every(
        (entry) => entry.accessKind == AdminAuditAccessKind.dataExport,
      ),
      isTrue,
    );
  });

  test('reading the log is itself logged', () async {
    expect(source.readsLogged, 0);
    await list();
    final views = await list(kind: AdminAuditAccessKind.accessLogView);
    expect(source.readsLogged, 2);
    expect(
      views.items.where((entry) => entry.actor.userId == 'staff-admin'),
      isNotEmpty,
    );
  });

  test('a moderator and support are 403', () async {
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      when(() => session.currentStaff).thenReturn(staffOf(role));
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
    }
  });
}
