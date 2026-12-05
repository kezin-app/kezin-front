import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_compliance/src/common/data/fakes/fake_log_seed.dart';
import 'package:admin_compliance/src/features/action_log/data/datasources/action_log_remote_data_source.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded stand-in for the action log operations, used offline and in
/// tests (`AdminBackend.fakeEnvironment`). It plays the server: super
/// admin, admin and moderator read, support is `FORBIDDEN`; entries are
/// newest first, filters narrow them, an unknown entry is
/// `AUDIT_ENTRY_NOT_FOUND`, and nothing can be written
/// (BRQ-13 R6, A17, AC6, AC13; Q-AUDITS-1).
@LazySingleton(
  as: ActionLogRemoteDataSource,
  env: [AdminBackend.fakeEnvironment],
)
class FakeActionLogRemoteDataSource implements ActionLogRemoteDataSource {
  FakeActionLogRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 200),
      );

  @visibleForTesting
  FakeActionLogRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final AdminStaffSessionContract _session;
  final Duration delay;

  static const _path = '/v1/admin/audits/actions';

  /// An entry of the emergency admin account, for tests and the demo.
  static const emergencyEntryId = '00000000-0000-4000-8000-0000000000e1';

  List<AdminAuditActionEntry>? _entries;

  List<AdminAuditActionEntry> get _seed =>
      _entries ??= FakeLogSeed.actionEntries(_now().toUtc());

  void _check(String method, String path) {
    final staff = _session.currentStaff;
    if (staff == null) {
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    if (staff.role == AdminStaffRole.support) {
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
    }
  }

  @override
  Future<AdminAuditActionEntryPageResponse> list({
    required int pageNumber,
    required int limit,
    String? actorId,
    String? action,
    String? module,
    String? objectType,
    String? objectId,
    String? caseId,
    bool? isEmergency,
    String? from,
    String? to,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    _check('GET', _path);
    final start = from == null ? null : DateTime.parse(from);
    final end = to == null ? null : DateTime.parse(to);
    final matching = [
      for (final entry in _seed)
        if ((actorId == null || entry.actor.userId == actorId) &&
            (action == null || entry.action == action) &&
            (module == null || entry.module == module) &&
            (objectType == null || entry.objectType == objectType) &&
            (objectId == null || entry.objectId == objectId) &&
            (caseId == null || entry.caseId == caseId) &&
            (isEmergency != true || entry.actor.isEmergency) &&
            (start == null || !entry.occurredAt.isBefore(start)) &&
            (end == null || !entry.occurredAt.isAfter(end)))
          entry,
    ]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final pages = matching.isEmpty ? 1 : (matching.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    return AdminAuditActionEntryPageResponse(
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
  }

  @override
  Future<AdminAuditActionEntry> get(String entryId) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final path = '$_path/$entryId';
    _check('GET', path);
    for (final entry in _seed) {
      if (entry.entryId == entryId) return entry;
    }
    throw fakeAdminApiError(
      path: path,
      method: 'GET',
      statusCode: 404,
      errorCode: 'AUDIT_ENTRY_NOT_FOUND',
    );
  }
}
