import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_compliance/src/features/incidents/data/datasources/incident_remote_data_source.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded stand-in for the incident operations until the incidents
/// backend serves them. It plays the server: super admin and admin only
/// (`FORBIDDEN` otherwise), the list is sorted by `discovered_at` or
/// `authority_due_at`, a discovery time after now is
/// `INCIDENT_DISCOVERED_IN_FUTURE`, an unknown incident is
/// `INCIDENT_NOT_FOUND`, and the authority deadline is the discovery time
/// plus one working day (Saturday and Sunday do not count here; the real
/// server uses the official calendar). The 75 % alert time and the overdue
/// flag are set on the seeded incidents the way the server's job would set
/// them. Every change is kept for the session (BRQ-13 S5, R10, A14, AC11).
@LazySingleton(as: IncidentRemoteDataSource)
class FakeIncidentRemoteDataSource implements IncidentRemoteDataSource {
  FakeIncidentRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 250),
      );

  @visibleForTesting
  FakeIncidentRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final AdminStaffSessionContract _session;
  final Duration delay;

  static const _path = '/v1/admin/incidents';

  /// The seeded incidents, for tests and the demo.
  static const overdueId = '10000000-0000-4000-8000-000000000004';
  static const alertedId = '10000000-0000-4000-8000-000000000003';
  static const notifiedId = '10000000-0000-4000-8000-000000000002';
  static const closedId = '10000000-0000-4000-8000-000000000001';

  static const _registrar = AdminIncidentStaffRef(
    userId: 'a0000000-0000-4000-8000-000000000001',
    displayName: 'Aigerim Admin',
  );

  Map<String, AdminIncidentResponse>? _incidents;
  int _next = 5;

  Map<String, AdminIncidentResponse> get _store =>
      _incidents ??= _seed(_now().toUtc());

  /// The deadline of an incident discovered at [discovered]: one working
  /// day later at the same time.
  static DateTime authorityDue(DateTime discovered) {
    var due = discovered.add(const Duration(days: 1));
    while (due.weekday == DateTime.saturday || due.weekday == DateTime.sunday) {
      due = due.add(const Duration(days: 1));
    }
    return due;
  }

  @override
  Future<AdminIncidentPageResponse> list({
    required int pageNumber,
    required int limit,
    required AdminUsersListAccountDeletionsSortingMethod sortingMethod,
    required String sortKey,
    AdminIncidentStatus? status,
  }) async {
    await _check('GET', _path);
    if (!const ['discovered_at', 'authority_due_at'].contains(sortKey)) {
      throw fakeAdminApiError(
        path: _path,
        method: 'GET',
        statusCode: 422,
        errorCode: 'INVALID_SORT_KEY',
      );
    }
    final filtered =
        [
          for (final incident in _store.values)
            if (status == null || incident.status == status) incident,
        ]..sort((a, b) {
          final order = sortKey == 'authority_due_at'
              ? a.authorityDueAt.compareTo(b.authorityDueAt)
              : a.discoveredAt.compareTo(b.discoveredAt);
          return sortingMethod ==
                  AdminUsersListAccountDeletionsSortingMethod.desc
              ? -order
              : order;
        });

    final pages = filtered.isEmpty ? 1 : (filtered.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    return AdminIncidentPageResponse(
      items: [
        for (final incident in filtered.skip((page - 1) * limit).take(limit))
          _summary(incident),
      ],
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
  Future<AdminIncidentResponse> create(AdminIncidentCreateRequest body) async {
    await _check('POST', _path);
    final now = _now().toUtc();
    if (body.discoveredAt.isAfter(now)) {
      throw fakeAdminApiError(
        path: _path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'INCIDENT_DISCOVERED_IN_FUTURE',
      );
    }
    if (body.title.trim().length < 3 ||
        body.description.trim().length < 10 ||
        body.systems.isEmpty) {
      throw fakeAdminApiError(
        path: _path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'VALIDATION_ERROR',
      );
    }
    final id = '10000000-0000-4000-8000-${_next.toString().padLeft(12, '0')}';
    final incident = AdminIncidentResponse(
      incidentId: id,
      incidentNumber: 'INC-${now.year}-${_next.toString().padLeft(3, '0')}',
      status: AdminIncidentStatus.open,
      classification: AdminIncidentClassification.undetermined,
      title: body.title.trim(),
      description: body.description.trim(),
      discoveredAt: body.discoveredAt.toUtc(),
      registeredAt: now,
      registeredBy: _staff(),
      responsiblePerson: body.responsiblePerson,
      systems: body.systems,
      dataCategories: body.dataCategories,
      subjectsCountEstimate: body.subjectsCountEstimate,
      consequences: body.consequences,
      authorityDueAt: authorityDue(body.discoveredAt.toUtc()),
      alerted75At: null,
      isAuthorityOverdue: false,
      authorityNotifiedAt: null,
      usersNotifiedAt: null,
      rootCause: null,
      fix: null,
      notBreachJustification: null,
      closedAt: null,
      closedBy: null,
      checklist: _emptyChecklist(),
      steps: const [],
      userNotices: const [],
    );
    _next++;
    _store[id] = incident;
    return incident;
  }

  @override
  Future<AdminIncidentResponse> get(String incidentId) async {
    await _check('GET', '$_path/$incidentId');
    return _find(incidentId, 'GET');
  }

  /// The stored incident, or `INCIDENT_NOT_FOUND`.
  AdminIncidentResponse _find(String incidentId, String method) {
    final incident = _store[incidentId];
    if (incident == null) {
      throw fakeAdminApiError(
        path: '$_path/$incidentId',
        method: method,
        statusCode: 404,
        errorCode: 'INCIDENT_NOT_FOUND',
      );
    }
    return incident;
  }

  Future<void> _check(String method, String path) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final staff = _session.currentStaff;
    if (staff == null) {
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    if (staff.role != AdminStaffRole.superAdmin &&
        staff.role != AdminStaffRole.admin) {
      throw fakeAdminApiError(
        path: path,
        method: method,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
    }
  }

  AdminIncidentStaffRef _staff() {
    final staff = _session.currentStaff;
    return staff == null
        ? _registrar
        : AdminIncidentStaffRef(
            userId: staff.userId,
            displayName: staff.displayName,
          );
  }

  static AdminIncidentSummary _summary(AdminIncidentResponse incident) =>
      AdminIncidentSummary(
        incidentId: incident.incidentId,
        incidentNumber: incident.incidentNumber,
        status: incident.status,
        classification: incident.classification,
        discoveredAt: incident.discoveredAt,
        authorityDueAt: incident.authorityDueAt,
        isAuthorityOverdue: incident.isAuthorityOverdue,
        title: incident.title,
        closedAt: incident.closedAt,
      );

  static List<AdminIncidentChecklistItem> _emptyChecklist() => [
    for (final kind in AdminIncidentChecklistItemKind.values)
      AdminIncidentChecklistItem(kind: kind, done: false, doneAt: null),
  ];

  static Map<String, AdminIncidentResponse> _seed(DateTime now) {
    AdminIncidentResponse incident({
      required String id,
      required int number,
      required AdminIncidentStatus status,
      required AdminIncidentClassification classification,
      required String title,
      required DateTime discovered,
      required bool overdue,
      DateTime? alerted,
      DateTime? authorityNotified,
      DateTime? closedAt,
    }) => AdminIncidentResponse(
      incidentId: id,
      incidentNumber: 'INC-${now.year}-${number.toString().padLeft(3, '0')}',
      status: status,
      classification: classification,
      title: title,
      description: 'Seeded incident for the demo: $title.',
      discoveredAt: discovered,
      registeredAt: discovered.add(const Duration(minutes: 30)),
      registeredBy: _registrar,
      responsiblePerson: 'Aigerim Admin',
      systems: const ['Mobile API'],
      dataCategories: const ['E-mail', 'Phone number'],
      subjectsCountEstimate: 120,
      consequences: null,
      authorityDueAt: authorityDue(discovered),
      alerted75At: alerted,
      isAuthorityOverdue: overdue,
      authorityNotifiedAt: authorityNotified,
      usersNotifiedAt: null,
      rootCause: closedAt == null ? null : 'A leaked access key.',
      fix: closedAt == null ? null : 'The key was rotated.',
      notBreachJustification: null,
      closedAt: closedAt,
      closedBy: closedAt == null ? null : _registrar,
      checklist: _emptyChecklist(),
      steps: const [],
      userNotices: const [],
    );
    final result = [
      incident(
        id: closedId,
        number: 1,
        status: AdminIncidentStatus.closed,
        classification: AdminIncidentClassification.personalDataBreach,
        title: 'Leaked access key of the media bucket',
        discovered: now.subtract(const Duration(days: 40)),
        overdue: false,
        authorityNotified: now.subtract(const Duration(days: 39)),
        closedAt: now.subtract(const Duration(days: 30)),
      ),
      incident(
        id: notifiedId,
        number: 2,
        status: AdminIncidentStatus.authorityNotified,
        classification: AdminIncidentClassification.personalDataBreach,
        title: 'Export file sent to a wrong address',
        discovered: now.subtract(const Duration(days: 6)),
        overdue: false,
        authorityNotified: now.subtract(const Duration(days: 5)),
      ),
      incident(
        id: alertedId,
        number: 3,
        status: AdminIncidentStatus.contained,
        classification: AdminIncidentClassification.undetermined,
        title: 'Unusual sign-in attempts on staff accounts',
        discovered: now.subtract(const Duration(hours: 20)),
        overdue: false,
        alerted: now.subtract(const Duration(hours: 2)),
      ),
      incident(
        id: overdueId,
        number: 4,
        status: AdminIncidentStatus.open,
        classification: AdminIncidentClassification.undetermined,
        title: 'Database backup found on a public bucket',
        discovered: now.subtract(const Duration(days: 4)),
        overdue: true,
        alerted: now.subtract(const Duration(days: 3)),
      ),
    ];
    return {for (final item in result) item.incidentId: item};
  }
}
