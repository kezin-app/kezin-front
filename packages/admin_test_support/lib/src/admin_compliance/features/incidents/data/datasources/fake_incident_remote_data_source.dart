// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/features/incidents/data/datasources/incident_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the incident operations until the incidents
/// backend serves them. It plays the server: super admin and admin only
/// (`FORBIDDEN` otherwise), the list is sorted by `discovered_at` or
/// `authority_due_at`, a discovery time after now is
/// `INCIDENT_DISCOVERED_IN_FUTURE`, an unknown incident is
/// `INCIDENT_NOT_FOUND`, and the authority deadline is the discovery time
/// plus one working day (Saturday and Sunday do not count here; the real
/// server uses the official calendar). The 75 % alert time and the overdue
/// flag are set on the seeded incidents the way the server's job would set
/// them. Every change is kept for the session (BRQ-13 S5, R10, A14, AC11).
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

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'compliance.incidents.list';
  static const createOp = 'compliance.incidents.create';
  static const getOp = 'compliance.incidents.get';
  static const recordStepOp = 'compliance.incidents.recordStep';
  static const authorityNoticeOp = 'compliance.incidents.authorityNotice';
  static const notifyUsersOp = 'compliance.incidents.notifyUsers';
  static const closeOp = 'compliance.incidents.close';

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

  /// Seeds an incident in any state, for tests: [status] and
  /// [classification] as given, the checklist steps in [done] marked done,
  /// the 75 % alert set when [alerted] and the deadline overdue when
  /// [overdue]. A closed incident gets its closing record, and a
  /// "not a breach" one its justification. Returns its id.
  @visibleForTesting
  String seedIncident({
    required AdminIncidentStatus status,
    AdminIncidentClassification classification =
        AdminIncidentClassification.undetermined,
    Set<AdminIncidentChecklistItemKind> done = const {},
    bool alerted = false,
    bool overdue = false,
  }) {
    final now = _now().toUtc();
    final id = '10000000-0000-4000-8000-${_next.toString().padLeft(12, '0')}';
    final number = _next;
    _next++;
    final discovered = now.subtract(Duration(hours: overdue ? 100 : 20));
    final closed = status == AdminIncidentStatus.closed;
    final notBreach =
        classification == AdminIncidentClassification.notPersonalDataBreach;
    final doneAt = now.subtract(const Duration(hours: 1));
    _store[id] = AdminIncidentResponse(
      incidentId: id,
      incidentNumber: 'INC-${now.year}-${number.toString().padLeft(3, '0')}',
      status: status,
      classification: classification,
      title: 'Seeded ${status.value} incident',
      description: 'An incident seeded in the state ${status.value}.',
      discoveredAt: discovered,
      registeredAt: discovered.add(const Duration(minutes: 30)),
      registeredBy: _registrar,
      responsiblePerson: 'Aigerim Admin',
      systems: const ['Mobile API'],
      dataCategories: const ['E-mail'],
      subjectsCountEstimate: 10,
      consequences: null,
      authorityDueAt: authorityDue(discovered),
      alerted75At: alerted ? now.subtract(const Duration(hours: 2)) : null,
      isAuthorityOverdue: overdue,
      authorityNotifiedAt:
          done.contains(
            AdminIncidentChecklistItemKind.notifyAuthority,
          )
          ? doneAt
          : null,
      usersNotifiedAt: done.contains(AdminIncidentChecklistItemKind.notifyUsers)
          ? doneAt
          : null,
      rootCause: closed ? 'A leaked access key.' : null,
      fix: closed ? 'The key was rotated.' : null,
      notBreachJustification: closed && notBreach
          ? 'No personal data was reachable.'
          : null,
      closedAt: closed ? doneAt : null,
      closedBy: closed ? _registrar : null,
      checklist: [
        for (final kind in AdminIncidentChecklistItemKind.values)
          AdminIncidentChecklistItem(
            kind: kind,
            done: done.contains(kind),
            doneAt: done.contains(kind) ? doneAt : null,
          ),
      ],
      steps: const [],
      userNotices: const [],
    );
    return id;
  }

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
    await FakeCallControl.instance.enter(listOp);
    await _check('GET', _path);
    if (!const ['discovered_at', 'authority_due_at'].contains(sortKey)) {
      throw fakeAdminApiError(
        path: _path,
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
    await FakeCallControl.instance.enter(createOp);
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
    await FakeCallControl.instance.enter(getOp);
    await _check('GET', '$_path/$incidentId');
    return _find(incidentId, 'GET');
  }

  @override
  Future<AdminIncidentResponse> recordStep(
    String incidentId,
    AdminIncidentStepCreateRequest body,
  ) async {
    await FakeCallControl.instance.enter(recordStepOp);
    final path = '$_path/$incidentId/steps';
    await _check('POST', path);
    final incident = _find(incidentId, 'POST');
    _requireOpen(incident, path);
    final kind = AdminIncidentStepKind.fromJson(body.kind.toJson());
    final note = body.note?.trim();
    if (body.kind == AdminIncidentStepCreateRequestKind.note &&
        (note == null || note.isEmpty)) {
      throw _error(path, 422, 'VALIDATION_ERROR');
    }
    final classification = body.classification;
    if (body.kind == AdminIncidentStepCreateRequestKind.assess &&
        (classification == null ||
            classification == AdminIncidentClassification.undetermined)) {
      throw _error(path, 422, 'INCIDENT_CLASSIFICATION_REQUIRED');
    }
    if (kind != AdminIncidentStepKind.note) _requireOrder(incident, kind, path);
    final updated = _append(
      incident,
      kind: kind,
      doneAt: body.doneAt.toUtc(),
      note: note,
      evidenceRef: body.evidenceRef,
      classification: body.classification,
    );
    _store[incidentId] = updated;
    return updated;
  }

  @override
  Future<AdminIncidentAuthorityNoticeResponse> authorityNotice(
    String incidentId,
  ) async {
    await FakeCallControl.instance.enter(authorityNoticeOp);
    await _check('GET', '$_path/$incidentId/authority-notice');
    final incident = _find(incidentId, 'GET');
    return AdminIncidentAuthorityNoticeResponse(
      incidentId: incidentId,
      operatorName: '[FOUNDER FULL NAME]',
      operatorContact: 'privacy@example.test',
      texts: AdminIncidentAuthorityNoticeResponseTexts(
        ru:
            'Уведомление об инциденте ${incident.incidentNumber}. '
            'Оператор: [FOUNDER FULL NAME]. Ответственное лицо: '
            '${incident.responsiblePerson}. Обнаружен: '
            '${incident.discoveredAt.toIso8601String()}. '
            'Системы: ${incident.systems.join(', ')}. '
            'Категории данных: ${incident.dataCategories.join(', ')}.',
        kk:
            '${incident.incidentNumber} инциденті туралы хабарландыру. '
            'Оператор: [FOUNDER FULL NAME]. Жауапты тұлға: '
            '${incident.responsiblePerson}. Анықталған уақыты: '
            '${incident.discoveredAt.toIso8601String()}. '
            'Жүйелер: ${incident.systems.join(', ')}. '
            'Деректер санаттары: ${incident.dataCategories.join(', ')}.',
      ),
      generatedAt: _now().toUtc(),
    );
  }

  @override
  Future<AdminIncidentResponse> notifyUsers(
    String incidentId,
    AdminIncidentUserNoticeRequest body,
  ) async {
    await FakeCallControl.instance.enter(notifyUsersOp);
    final path = '$_path/$incidentId/user-notices';
    await _check('POST', path);
    final incident = _find(incidentId, 'POST');
    _requireOpen(incident, path);
    final texts = [body.texts.ru, body.texts.kk, body.texts.en];
    if (texts.any((text) => text.trim().isEmpty)) {
      throw _error(path, 422, 'INCIDENT_NOTICE_TEXT_MISSING');
    }
    final listed =
        body.audience == AdminIncidentUserNoticeRequestAudience.listedUsers;
    if (listed && body.userIds.isEmpty) {
      throw _error(path, 422, 'VALIDATION_ERROR');
    }
    _requireOrder(incident, AdminIncidentStepKind.notifyUsers, path);
    final now = _now().toUtc();
    final withStep = _append(
      incident,
      kind: AdminIncidentStepKind.notifyUsers,
      doneAt: now,
      note: null,
      evidenceRef: null,
      classification: null,
    );
    final notice = AdminIncidentUserNotice(
      noticeId: 'notice-${incident.userNotices.length + 1}',
      audience: listed
          ? AdminIncidentUserNoticeAudience.listedUsers
          : AdminIncidentUserNoticeAudience.allActiveUsers,
      recipientsCount: listed ? body.userIds.length : allActiveUsers,
      channels: [
        for (final channel in body.channels)
          AdminIncidentUserNoticeChannelsItem.fromJson(channel.toJson()),
      ],
      sentAt: now,
      sentBy: _staff(),
    );
    final updated = _rebuild(
      withStep,
      userNotices: [...withStep.userNotices, notice],
    );
    _store[incidentId] = updated;
    return updated;
  }

  @override
  Future<AdminIncidentResponse> close(
    String incidentId,
    AdminIncidentCloseRequest body,
  ) async {
    await FakeCallControl.instance.enter(closeOp);
    final path = '$_path/$incidentId/close';
    await _check('POST', path);
    final incident = _find(incidentId, 'POST');
    _requireOpen(incident, path);
    final notBreach =
        incident.classification ==
        AdminIncidentClassification.notPersonalDataBreach;
    final justification = body.notBreachJustification?.trim();
    if (body.rootCause.trim().length < 5 ||
        body.fix.trim().length < 5 ||
        (notBreach && (justification == null || justification.length < 5))) {
      throw _error(path, 422, 'VALIDATION_ERROR');
    }
    bool done(String kind) => incident.checklist.any(
      (item) => item.kind.toJson() == kind && item.done,
    );
    final required = switch (incident.classification) {
      AdminIncidentClassification.undetermined => const ['assess'],
      AdminIncidentClassification.personalDataBreach => const [
        'notify_authority',
        'notify_users',
        'remediate',
      ],
      AdminIncidentClassification.notPersonalDataBreach => const <String>[],
    };
    if (!required.every(done)) {
      throw _error(path, 409, 'INCIDENT_STEPS_INCOMPLETE');
    }
    final closed = _rebuild(
      incident,
      status: AdminIncidentStatus.closed,
      rootCause: body.rootCause.trim(),
      fix: body.fix.trim(),
      notBreachJustification: notBreach ? justification : null,
      closedAt: _now().toUtc(),
      closedBy: _staff(),
    );
    _store[incidentId] = closed;
    return closed;
  }

  /// How many users "all active users" reaches in the fake.
  static const allActiveUsers = 1240;

  /// The order of the checklist (BRQ-13 S5 step 2). A step needs the ones
  /// before it, except that an incident assessed as "not a personal-data
  /// breach" needs neither notification. A step is recorded once.
  void _requireOrder(
    AdminIncidentResponse incident,
    AdminIncidentStepKind kind,
    String path,
  ) {
    const order = [
      AdminIncidentStepKind.contain,
      AdminIncidentStepKind.assess,
      AdminIncidentStepKind.notifyAuthority,
      AdminIncidentStepKind.notifyUsers,
      AdminIncidentStepKind.remediate,
      AdminIncidentStepKind.document,
    ];
    bool done(AdminIncidentStepKind step) => incident.checklist.any(
      (item) => item.kind.toJson() == step.toJson() && item.done,
    );
    final notBreach =
        incident.classification ==
        AdminIncidentClassification.notPersonalDataBreach;
    if (done(kind)) throw _error(path, 409, 'INCIDENT_STEP_ORDER_INVALID');
    for (final earlier in order.takeWhile((step) => step != kind)) {
      final skippable =
          notBreach &&
          (earlier == AdminIncidentStepKind.notifyAuthority ||
              earlier == AdminIncidentStepKind.notifyUsers);
      if (!done(earlier) && !skippable) {
        throw _error(path, 409, 'INCIDENT_STEP_ORDER_INVALID');
      }
    }
  }

  void _requireOpen(AdminIncidentResponse incident, String path) {
    if (incident.status == AdminIncidentStatus.closed) {
      throw _error(path, 409, 'INCIDENT_CLOSED');
    }
  }

  /// [incident] with one more step: the checklist item is done, the status
  /// moves forward and the dates the server keeps are set.
  AdminIncidentResponse _append(
    AdminIncidentResponse incident, {
    required AdminIncidentStepKind kind,
    required DateTime doneAt,
    required String? note,
    required String? evidenceRef,
    required AdminIncidentClassification? classification,
  }) {
    final now = _now().toUtc();
    final step = AdminIncidentStep(
      stepId: 'step-${incident.steps.length + 1}',
      kind: kind,
      doneAt: doneAt,
      note: note,
      evidenceRef: evidenceRef,
      classification: classification,
      recordedBy: _staff(),
      recordedAt: now,
    );
    final status = switch (kind) {
      AdminIncidentStepKind.contain => AdminIncidentStatus.contained,
      AdminIncidentStepKind.notifyAuthority =>
        AdminIncidentStatus.authorityNotified,
      AdminIncidentStepKind.notifyUsers => AdminIncidentStatus.usersNotified,
      AdminIncidentStepKind.remediate => AdminIncidentStatus.remediated,
      _ => incident.status,
    };
    return _rebuild(
      incident,
      status: status,
      classification: kind == AdminIncidentStepKind.assess
          ? classification
          : null,
      authorityNotifiedAt: kind == AdminIncidentStepKind.notifyAuthority
          ? doneAt
          : null,
      usersNotifiedAt: kind == AdminIncidentStepKind.notifyUsers
          ? doneAt
          : null,
      steps: [...incident.steps, step],
      checklist: kind == AdminIncidentStepKind.note
          ? incident.checklist
          : [
              for (final item in incident.checklist)
                if (item.kind.toJson() == kind.toJson())
                  AdminIncidentChecklistItem(
                    kind: item.kind,
                    done: true,
                    doneAt: doneAt,
                  )
                else
                  item,
            ],
    );
  }

  static AdminIncidentResponse _rebuild(
    AdminIncidentResponse incident, {
    AdminIncidentStatus? status,
    AdminIncidentClassification? classification,
    DateTime? authorityNotifiedAt,
    DateTime? usersNotifiedAt,
    List<AdminIncidentStep>? steps,
    List<AdminIncidentChecklistItem>? checklist,
    List<AdminIncidentUserNotice>? userNotices,
    String? rootCause,
    String? fix,
    String? notBreachJustification,
    DateTime? closedAt,
    AdminIncidentStaffRef? closedBy,
  }) => AdminIncidentResponse(
    incidentId: incident.incidentId,
    incidentNumber: incident.incidentNumber,
    status: status ?? incident.status,
    classification: classification ?? incident.classification,
    title: incident.title,
    description: incident.description,
    discoveredAt: incident.discoveredAt,
    registeredAt: incident.registeredAt,
    registeredBy: incident.registeredBy,
    responsiblePerson: incident.responsiblePerson,
    systems: incident.systems,
    dataCategories: incident.dataCategories,
    subjectsCountEstimate: incident.subjectsCountEstimate,
    consequences: incident.consequences,
    authorityDueAt: incident.authorityDueAt,
    alerted75At: incident.alerted75At,
    isAuthorityOverdue: incident.isAuthorityOverdue,
    authorityNotifiedAt: authorityNotifiedAt ?? incident.authorityNotifiedAt,
    usersNotifiedAt: usersNotifiedAt ?? incident.usersNotifiedAt,
    rootCause: rootCause ?? incident.rootCause,
    fix: fix ?? incident.fix,
    notBreachJustification:
        notBreachJustification ?? incident.notBreachJustification,
    closedAt: closedAt ?? incident.closedAt,
    closedBy: closedBy ?? incident.closedBy,
    checklist: checklist ?? incident.checklist,
    steps: steps ?? incident.steps,
    userNotices: userNotices ?? incident.userNotices,
  );

  static DioException _error(String path, int statusCode, String errorCode) =>
      fakeAdminApiError(
        path: path,
        method: 'POST',
        statusCode: statusCode,
        errorCode: errorCode,
      );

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
