// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/features/server_config/data/datasources/server_config_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the parameter and working-calendar operations until
/// the app_configs backend serves them. It plays the server: every role
/// reads, only super admin and admin write (`FORBIDDEN` otherwise), an
/// unknown key is `APP_CONFIG_KEY_UNKNOWN`, a value of the wrong type is
/// `APP_CONFIG_VALUE_TYPE_MISMATCH` and a reason outside 5 to 1000
/// characters is `VALIDATION_ERROR` (BRQ-04 A14; BRQ-13 R2, R3, AC2).
class FakeServerConfigRemoteDataSource implements ServerConfigRemoteDataSource {
  FakeServerConfigRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 200),
      );

  @visibleForTesting
  FakeServerConfigRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  }) {
    final seeded = _now().toUtc().subtract(const Duration(days: 5));
    _parameters.addAll([
      _Parameter(
        'events.pilot_pre_review_enabled',
        AdminAppParameterValueType.bool2,
        'Every new event is reviewed before it is published (pilot).',
        seeded,
        boolValue: true,
      ),
      _Parameter(
        'events.max_places_per_event',
        AdminAppParameterValueType.int2,
        'The most places an event may offer.',
        seeded,
        intValue: 30,
      ),
      _Parameter(
        'metrics.daily_users_alert_threshold',
        AdminAppParameterValueType.int2,
        'Daily users from Kazakhstan that raise the early warning.',
        seeded,
        intValue: 800,
      ),
    ]);
    for (final entry in const [
      ('2026-12-16', false, 'Independence Day'),
      ('2026-12-17', false, 'Independence Day'),
      ('2026-12-26', true, 'Working Saturday, transferred from 2026-12-18'),
      ('2027-01-01', false, "New Year's Day"),
      ('2027-01-02', false, "New Year's Day"),
    ]) {
      _days[entry.$1] = _Day(entry.$2, entry.$3, seeded);
    }
  }

  final DateTime Function() _now;
  final AdminStaffSessionContract _session;
  final Duration delay;

  static const _path = '/v1/admin/app-config';

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listParametersOp = 'compliance.server_config.listParameters';
  static const updateParameterOp = 'compliance.server_config.updateParameter';
  static const listCalendarDaysOp = 'compliance.server_config.listCalendarDays';
  static const updateCalendarDayOp =
      'compliance.server_config.updateCalendarDay';

  final List<_Parameter> _parameters = [];
  final Map<String, _Day> _days = {};

  void _guard(String method, String path, {required bool write}) {
    final staff = _session.currentStaff;
    if (staff == null) _fail(method, path, 401, 'UNAUTHORIZED');
    if (write &&
        staff.role != AdminStaffRole.superAdmin &&
        staff.role != AdminStaffRole.admin) {
      _fail(method, path, 403, 'FORBIDDEN');
    }
  }

  Never _fail(String method, String path, int status, String code) =>
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: status,
        errorCode: code,
      );

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  PaginationMeta _meta(int page, int limit, int total) {
    final pages = total == 0 ? 1 : (total / limit).ceil();
    return PaginationMeta(
      page: page.clamp(1, pages),
      limit: limit,
      totalItems: total,
      totalPages: pages,
      hasNext: page < pages,
      hasPrevious: page > 1,
    );
  }

  @override
  Future<AdminAppParameterPageResponse> listParameters({
    required int pageNumber,
    required int limit,
  }) async {
    await FakeCallControl.instance.enter(listParametersOp);
    await _wait();
    _guard('GET', '$_path/parameters', write: false);
    final sorted = [..._parameters]..sort((a, b) => a.key.compareTo(b.key));
    final meta = _meta(pageNumber, limit, sorted.length);
    return AdminAppParameterPageResponse(
      items: [
        for (final item in sorted.skip((meta.page - 1) * limit).take(limit))
          item.view(),
      ],
      pagination: meta,
    );
  }

  @override
  Future<AdminAppParameter> updateParameter(
    String key,
    AdminAppParameterUpdateRequest body,
  ) async {
    await FakeCallControl.instance.enter(updateParameterOp);
    await _wait();
    final path = '$_path/parameters/$key';
    _guard('PUT', path, write: true);
    final index = _parameters.indexWhere((item) => item.key == key);
    if (index < 0) _fail('PUT', path, 404, 'APP_CONFIG_KEY_UNKNOWN');
    final current = _parameters[index];
    final isBool = current.type == AdminAppParameterValueType.bool2;
    if (isBool
        ? body.boolValue == null || body.intValue != null
        : body.intValue == null || body.boolValue != null) {
      _fail('PUT', path, 422, 'APP_CONFIG_VALUE_TYPE_MISMATCH');
    }
    if (body.reason.length < 5 || body.reason.length > 1000) {
      _fail('PUT', path, 422, 'VALIDATION_ERROR');
    }
    return (_parameters[index] = _Parameter(
      current.key,
      current.type,
      current.description,
      _now().toUtc(),
      boolValue: body.boolValue,
      intValue: body.intValue,
    )).view();
  }

  @override
  Future<AdminAppCalendarDayPageResponse> listCalendarDays({
    required int pageNumber,
    required int limit,
  }) async {
    await FakeCallControl.instance.enter(listCalendarDaysOp);
    await _wait();
    _guard('GET', '$_path/working-calendar', write: false);
    final keys = _days.keys.toList()..sort();
    final meta = _meta(pageNumber, limit, keys.length);
    return AdminAppCalendarDayPageResponse(
      items: [
        for (final day in keys.skip((meta.page - 1) * limit).take(limit))
          _days[day]?.view(day) ??
              AdminAppCalendarDay(
                day: day,
                isWorkingDay: false,
                note: null,
                updatedAt: _now().toUtc(),
              ),
      ],
      pagination: meta,
    );
  }

  @override
  Future<AdminAppCalendarDay> updateCalendarDay(
    String day,
    AdminAppCalendarDayUpdateRequest body,
  ) async {
    await FakeCallControl.instance.enter(updateCalendarDayOp);
    await _wait();
    final path = '$_path/working-calendar/$day';
    _guard('PUT', path, write: true);
    if (DateTime.tryParse(day) == null || (body.note?.length ?? 0) > 200) {
      _fail('PUT', path, 422, 'VALIDATION_ERROR');
    }
    return (_days[day] = _Day(
      body.isWorkingDay,
      body.note,
      _now().toUtc(),
    )).view(day);
  }
}

class _Parameter {
  _Parameter(
    this.key,
    this.type,
    this.description,
    this.updatedAt, {
    this.boolValue,
    this.intValue,
  });

  final String key;
  final AdminAppParameterValueType type;
  final String description;
  final DateTime updatedAt;
  final bool? boolValue;
  final int? intValue;

  AdminAppParameter view() => AdminAppParameter(
    key: key,
    valueType: type,
    boolValue: boolValue,
    intValue: intValue,
    description: description,
    updatedAt: updatedAt,
  );
}

class _Day {
  _Day(this.working, this.note, this.updatedAt);

  final bool working;
  final String? note;
  final DateTime updatedAt;

  AdminAppCalendarDay view(String day) => AdminAppCalendarDay(
    day: day,
    isWorkingDay: working,
    note: note,
    updatedAt: updatedAt,
  );
}
