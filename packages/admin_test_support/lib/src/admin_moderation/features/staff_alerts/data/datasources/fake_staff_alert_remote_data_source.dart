// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/staff_alerts/data/datasources/staff_alert_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the staff alert operations until the notifications
/// backend serves them. It plays the server: each alert is addressed to some
/// roles, the list is newest first, read state is kept per staff member for
/// the session, and an unknown alert is `ADMIN_STAFF_ALERT_NOT_FOUND`
/// (BRQ-13 A2, A13, A14, A17; AC3, AC13).
class FakeStaffAlertRemoteDataSource implements StaffAlertRemoteDataSource {
  FakeStaffAlertRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 200),
      );

  @visibleForTesting
  FakeStaffAlertRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  }) : _seed = _alerts(_now().toUtc());

  final DateTime Function() _now;
  final AdminStaffSessionContract _session;
  final Duration delay;
  final List<_Seeded> _seed;

  /// The alerts a staff member has read, by staff id.
  final Map<String, Map<String, DateTime>> _read = {};

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'staff_alerts.list';
  static const markReadOp = 'staff_alerts.mark_read';

  static const _path = '/v1/admin/notifications/staff-alerts';

  /// The id of an alert addressed to every role, for tests and the demo.
  static const deadlineAlertId = 'staff-alert-1';

  @override
  Future<AdminStaffAlertPageResponse> list({
    required int pageNumber,
    required int limit,
    required bool unreadOnly,
    bool background = false,
  }) async {
    await FakeCallControl.instance.enter(listOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final staff = _session.currentStaff;
    if (staff == null) throw _error(401, 'UNAUTHORIZED', 'GET', _path);
    final mine = [
      for (final seeded in _seed)
        if (seeded.roles.contains(staff.role))
          _view(seeded.alert, staff.userId),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final unread = mine.where((alert) => alert.readAt == null).toList();
    final filtered = unreadOnly ? unread : mine;
    final pages = filtered.isEmpty ? 1 : (filtered.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    final items = filtered.skip((page - 1) * limit).take(limit).toList();
    return AdminStaffAlertPageResponse(
      items: items,
      unreadCount: unread.length,
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: filtered.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AdminStaffAlert> markRead(String alertId) async {
    await FakeCallControl.instance.enter(markReadOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final staff = _session.currentStaff;
    final path = '$_path/$alertId/read';
    if (staff == null) throw _error(401, 'UNAUTHORIZED', 'POST', path);
    final matches = _seed.where(
      (seeded) =>
          seeded.alert.alertId == alertId && seeded.roles.contains(staff.role),
    );
    if (matches.isEmpty) {
      throw _error(404, 'ADMIN_STAFF_ALERT_NOT_FOUND', 'POST', path);
    }
    _read
        .putIfAbsent(staff.userId, () => {})
        .putIfAbsent(
          alertId,
          () => _now().toUtc(),
        );
    return _view(matches.first.alert, staff.userId);
  }

  AdminStaffAlert _view(AdminStaffAlert alert, String staffId) =>
      AdminStaffAlert(
        alertId: alert.alertId,
        alertType: alert.alertType,
        title: alert.title,
        body: alert.body,
        objectType: alert.objectType,
        objectId: alert.objectId,
        createdAt: alert.createdAt,
        readAt: _read[staffId]?[alert.alertId] ?? alert.readAt,
      );

  static DioException _error(
    int status,
    String code,
    String method,
    String path,
  ) => fakeAdminApiError(
    path: path,
    method: method,
    statusCode: status,
    errorCode: code,
  );

  static const _all = {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  };

  /// Alerts newest first by the hour. The case ids are the seeded cases of
  /// the fake queue, so a link opens a real fake case.
  static List<_Seeded> _alerts(DateTime now) => [
    _Seeded(
      _all,
      AdminStaffAlert(
        alertId: deadlineAlertId,
        alertType: AdminStaffAlertType.caseDeadline80,
        title: 'Case C-2026-0412 is at 80 % of its legal deadline',
        body: 'Decide the case before the legal deadline passes.',
        objectType: AdminStaffAlertObjectType.case2,
        objectId: 'case-C-2026-0412',
        createdAt: now.subtract(const Duration(hours: 1)),
        readAt: null,
      ),
    ),
    _Seeded(
      const {AdminStaffRole.superAdmin},
      AdminStaffAlert(
        alertId: 'staff-alert-2',
        alertType: AdminStaffAlertType.emergencyAdminActivity,
        title: 'Emergency admin signed in',
        body: 'The emergency account signed in and acted on a case.',
        objectType: AdminStaffAlertObjectType.auditEntry,
        objectId: '00000000-0000-0000-0000-0000000000a2',
        createdAt: now.subtract(const Duration(hours: 3)),
        readAt: null,
      ),
    ),
    _Seeded(
      const {AdminStaffRole.superAdmin, AdminStaffRole.admin},
      AdminStaffAlert(
        alertId: 'staff-alert-3',
        alertType: AdminStaffAlertType.dailyUsersThreshold,
        title: 'Users from Kazakhstan: 80 000 warning',
        body: 'The counter of users from Kazakhstan reached the early warning.',
        objectType: AdminStaffAlertObjectType.kzUserCount,
        objectId: null,
        createdAt: now.subtract(const Duration(hours: 8)),
        readAt: null,
      ),
    ),
    _Seeded(
      const {AdminStaffRole.superAdmin, AdminStaffRole.admin},
      AdminStaffAlert(
        alertId: 'staff-alert-4',
        alertType: AdminStaffAlertType.incidentDeadline75,
        title: 'Incident at 75 % of its notification deadline',
        body: 'Notify the authority before the deadline passes.',
        objectType: AdminStaffAlertObjectType.incident,
        objectId: '00000000-0000-0000-0000-0000000000a4',
        createdAt: now.subtract(const Duration(days: 1)),
        readAt: null,
      ),
    ),
    _Seeded(
      const {
        AdminStaffRole.superAdmin,
        AdminStaffRole.admin,
        AdminStaffRole.moderator,
      },
      AdminStaffAlert(
        alertId: 'staff-alert-5',
        alertType: AdminStaffAlertType.ageReviewQueued,
        title: 'A new age review is waiting',
        body: 'Someone retried to register with another date of birth.',
        objectType: AdminStaffAlertObjectType.user,
        objectId: null,
        createdAt: now.subtract(const Duration(days: 2)),
        readAt: null,
      ),
    ),
    _Seeded(
      _all,
      AdminStaffAlert(
        alertId: 'staff-alert-6',
        alertType: AdminStaffAlertType.caseOverdue,
        title: 'Case C-2026-0431 is overdue',
        body: 'The legal deadline has passed.',
        objectType: AdminStaffAlertObjectType.case2,
        objectId: 'case-C-2026-0431',
        createdAt: now.subtract(const Duration(days: 3)),
        readAt: now.subtract(const Duration(days: 2)),
      ),
    ),
  ];
}

class _Seeded {
  const _Seeded(this.roles, this.alert);

  final Set<AdminStaffRole> roles;
  final AdminStaffAlert alert;
}
