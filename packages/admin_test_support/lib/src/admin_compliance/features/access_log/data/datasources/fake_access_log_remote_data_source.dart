// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/features/access_log/data/datasources/access_log_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_compliance/common/data/fakes/fake_log_seed.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the access log operation, used in
/// tests. It plays the server: super admin
/// and admin read, moderator and support are `FORBIDDEN`; entries are newest
/// first and filters narrow them.
/// Reading the log is itself logged, as the server does: each read adds an
/// `access_log_view` entry (BRQ-13 R7).
class FakeAccessLogRemoteDataSource implements AccessLogRemoteDataSource {
  FakeAccessLogRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 200),
      );

  @visibleForTesting
  FakeAccessLogRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final AdminStaffSessionContract _session;
  final Duration delay;

  static const _path = '/v1/admin/audits/access';

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'compliance.access_log.list';

  late final List<AdminAuditAccessEntry> _entries = [
    ...FakeLogSeed.accessEntries(_now().toUtc()),
  ];

  /// How many reads the fake has logged.
  int get readsLogged => _reads;
  int _reads = 0;

  static String _hex(int n) => n.toRadixString(16).padLeft(12, '0');

  @override
  Future<AdminAuditAccessEntryPageResponse> list({
    required int pageNumber,
    required int limit,
    String? actorId,
    String? objectType,
    String? objectId,
    AdminAuditAccessKind? accessKind,
    String? from,
    String? to,
  }) async {
    await FakeCallControl.instance.enter(listOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final staff = _session.currentStaff;
    if (staff == null) {
      throw fakeAdminApiError(
        path: _path,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    if (staff.role != AdminStaffRole.superAdmin &&
        staff.role != AdminStaffRole.admin) {
      throw fakeAdminApiError(
        path: _path,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
    }
    final start = from == null ? null : DateTime.parse(from);
    final end = to == null ? null : DateTime.parse(to);
    final matching = [
      for (final entry in _entries)
        if ((actorId == null || entry.actor.userId == actorId) &&
            (objectType == null || entry.objectType == objectType) &&
            (objectId == null || entry.objectId == objectId) &&
            (accessKind == null || entry.accessKind == accessKind) &&
            (start == null || !entry.occurredAt.isBefore(start)) &&
            (end == null || !entry.occurredAt.isAfter(end)))
          entry,
    ]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final pages = matching.isEmpty ? 1 : (matching.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    final response = AdminAuditAccessEntryPageResponse(
      items: matching.skip((page - 1) * limit).take(limit).toList(),
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: matching.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
    _reads++;
    _entries.add(
      AdminAuditAccessEntry(
        entryId: '20000000-0000-4000-8000-${_hex(_reads)}',
        occurredAt: _now().toUtc(),
        actor: AdminAuditActor(
          actorKind: AdminAuditActorActorKind.staff,
          userId: staff.userId,
          displayName: staff.displayName,
          role: switch (staff.role) {
            AdminStaffRole.superAdmin => StaffRole.superAdmin,
            AdminStaffRole.admin => StaffRole.admin,
            AdminStaffRole.moderator => StaffRole.moderator,
            AdminStaffRole.support => StaffRole.support,
          },
          isEmergency: false,
        ),
        accessKind: AdminAuditAccessKind.accessLogView,
        objectType: 'access_log',
        objectId: null,
        reason: null,
        caseId: null,
        purgeAfter: _now()
            .toUtc()
            .add(const Duration(days: 365))
            .toIso8601String()
            .substring(0, 10),
      ),
    );
    return response;
  }
}
