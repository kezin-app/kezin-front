import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_compliance/features/server_config/data/datasources/fake_server_config_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/log_fixtures.dart';

void main() {
  late MockSession session;
  late FakeServerConfigRemoteDataSource source;

  setUp(() {
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    source = FakeServerConfigRemoteDataSource.withClock(
      () => fixtureNow,
      session,
    );
  });

  Matcher failsWith(int status, String code) => throwsA(
    isA<DioException>()
        .having((e) => e.response?.statusCode, 'status', status)
        .having(
          (e) =>
              ((e.response?.data as Map<String, Object?>?)?['details']
                  as Map<String, Object?>?)?['error_code'],
          'code',
          code,
        ),
  );

  test('lists parameters by key and changes a value', () async {
    final page = await source.listParameters(pageNumber: 1, limit: 25);
    final keys = page.items.map((p) => p.key).toList();
    expect([...keys]..sort(), keys);
    final saved = await source.updateParameter(
      'events.pilot_pre_review_enabled',
      const AdminAppParameterUpdateRequest(
        boolValue: false,
        intValue: null,
        reason: 'Pilot ended',
      ),
    );
    expect(saved.boolValue, isFalse);
  });

  test('refuses an unknown key, a wrong type and a short reason', () async {
    await expectLater(
      source.updateParameter(
        'no.such_key',
        const AdminAppParameterUpdateRequest(
          boolValue: true,
          intValue: null,
          reason: 'Because',
        ),
      ),
      failsWith(404, 'APP_CONFIG_KEY_UNKNOWN'),
    );
    await expectLater(
      source.updateParameter(
        'events.max_places_per_event',
        const AdminAppParameterUpdateRequest(
          boolValue: true,
          intValue: null,
          reason: 'Because',
        ),
      ),
      failsWith(422, 'APP_CONFIG_VALUE_TYPE_MISMATCH'),
    );
    await expectLater(
      source.updateParameter(
        'events.max_places_per_event',
        const AdminAppParameterUpdateRequest(
          boolValue: null,
          intValue: 5,
          reason: 'no',
        ),
      ),
      failsWith(422, 'VALIDATION_ERROR'),
    );
  });

  test('lists calendar days by day and marks a day', () async {
    final before = await source.listCalendarDays(pageNumber: 1, limit: 25);
    final days = before.items.map((d) => d.day).toList();
    expect([...days]..sort(), days);
    final saved = await source.updateCalendarDay(
      '2026-12-31',
      const AdminAppCalendarDayUpdateRequest(
        isWorkingDay: false,
        note: 'Day off',
      ),
    );
    expect(saved.isWorkingDay, isFalse);
    final after = await source.listCalendarDays(pageNumber: 1, limit: 25);
    expect(after.items.length, before.items.length + 1);
  });

  test('moderator and support read but are 403 on writes', () async {
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      expect(
        (await source.listCalendarDays(pageNumber: 1, limit: 25)).items,
        isNotEmpty,
      );
      await expectLater(
        source.updateCalendarDay(
          '2026-12-31',
          const AdminAppCalendarDayUpdateRequest(
            isWorkingDay: false,
            note: null,
          ),
        ),
        failsWith(403, 'FORBIDDEN'),
      );
    }
  });
}
