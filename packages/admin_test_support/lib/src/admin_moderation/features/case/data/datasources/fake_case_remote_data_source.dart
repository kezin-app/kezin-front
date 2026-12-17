// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/data/datasources/case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/models/case_list_remote_request.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_appeals.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_actions.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_assignments.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_replies.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_triage.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_event_reviews.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_police_reports.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_registered_cases.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_report_seed.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for `admin_reports_get_case`,
/// `admin_reports_list_cases` and `admin_reports_assign_case` until the
/// reports backend exists. It plays the server: the cases are the ones the
/// fake queue lists (same ids, kinds, categories, assignees and deadlines,
/// built from `FakeReportSeed.seed`), plus the member cases of
/// the case group `group-1` (4) and the invitation file `file-1` (7), each
/// with its own reporter and deadline (D-36). Reporters repeat across
/// cases, so a party has prior cases. An assignment is kept in
/// [FakeCaseAssignments], so the queue shows it, and assigning a case of a
/// group assigns every open member case. Errors come as the contract's
/// `ErrorResponse` bodies: `REPORT_CASE_NOT_FOUND` (404),
/// `ADMIN_REPORT_ASSIGNEE_INVALID` (422) and `ADMIN_REPORT_CASE_CLOSED`
/// (409). The signed image URLs are placeholders that do not load.
class FakeCaseRemoteDataSource implements CaseRemoteDataSource {
  FakeCaseRemoteDataSource(
    FakeCaseAssignments assignments,
    FakeCaseTriage triage,
    FakeCaseActions actions,
    FakeCaseReplies replies,
    FakeEventReviews eventReviews,
    FakeAppeals appeals,
    FakeRegisteredCases registered,
    FakePoliceReports police,
  ) : this.withClock(
        DateTime.now,
        delay: const Duration(milliseconds: 300),
        assignments: assignments,
        triage: triage,
        actions: actions,
        replies: replies,
        eventReviews: eventReviews,
        appeals: appeals,
        registered: registered,
        police: police,
      );

  @visibleForTesting
  FakeCaseRemoteDataSource.withClock(
    this._now, {
    this.delay = Duration.zero,
    FakeCaseAssignments? assignments,
    FakeCaseTriage? triage,
    FakeCaseActions? actions,
    FakeCaseReplies? replies,
    FakeEventReviews? eventReviews,
    FakeAppeals? appeals,
    FakeRegisteredCases? registered,
    FakePoliceReports? police,
  }) : _assignments = assignments ?? FakeCaseAssignments(),
       _triage = triage ?? FakeCaseTriage(),
       _actions = actions ?? FakeCaseActions(),
       _replies = replies ?? FakeCaseReplies(),
       _eventReviews = eventReviews ?? FakeEventReviews(),
       _appeals = appeals ?? FakeAppeals(),
       _registered = registered ?? FakeRegisteredCases(),
       _police = police ?? FakePoliceReports();

  final DateTime Function() _now;
  final Duration delay;
  final FakeCaseAssignments _assignments;
  final FakeCaseTriage _triage;
  final FakeCaseActions _actions;
  final FakeCaseReplies _replies;
  final FakeEventReviews _eventReviews;
  final FakeAppeals _appeals;
  final FakeRegisteredCases _registered;
  final FakePoliceReports _police;

  static const _casesPath = '/v1/admin/reports/cases';

  static const _staff = [
    AdminReportStaffRef(
      userId: FakeReportSeed.moderatorId,
      displayName: 'Moderator',
      role: StaffRole.moderator,
    ),
    AdminReportStaffRef(
      userId: FakeReportSeed.adminId,
      displayName: 'Admin',
      role: StaffRole.admin,
    ),
    AdminReportStaffRef(
      userId: 'fake-staff-super_admin',
      displayName: 'Super admin',
      role: StaffRole.superAdmin,
    ),
  ];

  static const _reporters = [
    PersonRef(
      userId: 'fake-user-aigerim',
      displayName: 'Aigerim',
      avatar: null,
      isDeleted: false,
    ),
    PersonRef(
      userId: 'fake-user-dias',
      displayName: 'Dias',
      avatar: null,
      isDeleted: false,
    ),
    PersonRef(
      userId: 'fake-user-dana',
      displayName: 'Dana',
      avatar: null,
      isDeleted: false,
    ),
    PersonRef(
      userId: 'fake-user-ruslan',
      displayName: 'Ruslan',
      avatar: null,
      isDeleted: false,
    ),
  ];

  static const _owners = [
    PersonRef(
      userId: 'fake-user-askar',
      displayName: 'Askar',
      avatar: null,
      isDeleted: false,
    ),
    PersonRef(
      userId: 'fake-user-madina',
      displayName: 'Madina',
      avatar: null,
      isDeleted: false,
    ),
    PersonRef(
      userId: 'fake-user-marat',
      displayName: 'Marat',
      avatar: null,
      isDeleted: false,
    ),
  ];

  /// The operations a test can hold, count or fail with `FakeCallControl`.
  static const getOp = 'moderation_case.get';
  static const listOp = 'moderation_case.list';
  static const assignOp = 'moderation_case.assign';
  static const triageOp = 'moderation_case.triage';

  @override
  Future<AdminReportCaseResponse> getCase(String caseId) async {
    await FakeCallControl.instance.enter(getOp);
    await _wait();
    return _find(caseId).detail;
  }

  @override
  Future<AdminReportCasePageResponse> listCases(
    CaseListRemoteRequest request,
  ) async {
    await FakeCallControl.instance.enter(listOp);
    await _wait();
    final items = [
      for (final entry in _cases())
        if (_matches(entry.item, request)) entry.item,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final limit = request.limit < 1 ? 20 : request.limit;
    final totalPages = items.isEmpty ? 1 : (items.length / limit).ceil();
    final page = request.pageNumber.clamp(1, totalPages);
    final start = (page - 1) * limit;
    final end = (start + limit).clamp(0, items.length);
    return AdminReportCasePageResponse(
      items: items.sublist(start, end),
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: items.length,
        totalPages: totalPages,
        hasNext: page < totalPages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AdminReportCaseResponse> assignCase({
    required String caseId,
    required String? assigneeStaffId,
  }) async {
    await FakeCallControl.instance.enter(assignOp);
    await _wait();
    final found = _find(caseId);
    AdminReportStaffRef? assignee;
    if (assigneeStaffId != null) {
      final match = _staff.where((staff) => staff.userId == assigneeStaffId);
      if (match.isEmpty) {
        throw _error(422, 'ADMIN_REPORT_ASSIGNEE_INVALID', 'PUT');
      }
      assignee = match.first;
    }
    if (found.detail.status == AdminReportCaseStatus.closed) {
      throw _error(409, 'ADMIN_REPORT_CASE_CLOSED', 'PUT');
    }
    final groupId = found.item.caseGroupId;
    _assignments.assign([
      caseId,
      if (groupId != null) ...[
        groupId,
        for (final member in _cases())
          if (member.item.caseGroupId == groupId &&
              member.detail.status != AdminReportCaseStatus.closed)
            member.item.caseId,
      ],
    ], assignee);
    return _find(caseId).detail;
  }

  @override
  Future<AdminReportCaseResponse> triageCase({
    required String caseId,
    required AdminReportSeverity severity,
    required String? note,
  }) async {
    await FakeCallControl.instance.enter(triageOp);
    await _wait();
    final found = _find(caseId);
    final status = found.detail.status;
    if (status == AdminReportCaseStatus.closed) {
      throw _error(409, 'ADMIN_REPORT_CASE_CLOSED', 'POST');
    }
    // S1 and S2 are due in 5 days, S3 and S4 in 10, counted from receipt;
    // the legal deadline never changes (BRQ-11 R3).
    final days =
        severity == AdminReportSeverity.s1 || severity == AdminReportSeverity.s2
        ? 5
        : 10;
    _triage.save(
      caseId,
      FakeTriageResult(
        severity: severity,
        status: status == AdminReportCaseStatus.received
            ? AdminReportCaseStatus.triaged
            : status,
        targetDueAt: found.detail.deadlines.createdAt.add(Duration(days: days)),
        triagedAt: found.detail.deadlines.createdAt.add(
          const Duration(hours: 1),
        ),
      ),
    );
    return _find(caseId).detail;
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  DioException _error(int status, String code, String method) =>
      fakeAdminApiError(
        path: _casesPath,
        method: method,
        statusCode: status,
        errorCode: code,
      );

  _FakeCase _find(String caseId) {
    for (final entry in _cases()) {
      if (entry.item.caseId == caseId) return entry;
    }
    throw _error(404, 'REPORT_CASE_NOT_FOUND', 'GET');
  }

  static bool _matches(AdminReportCaseListItem item, CaseListRemoteRequest r) {
    final group = r.caseGroupId;
    if (group != null && item.caseGroupId != group) return false;
    final reporter = r.reporterUserId;
    if (reporter != null && item.reporter?.userId != reporter) return false;
    final owner = r.targetOwnerUserId;
    if (owner != null && item.targetOwner?.userId != owner) return false;
    final number = r.caseNumber;
    if (number != null && item.caseNumber != number) return false;
    return true;
  }

  /// Every seeded case as the server would answer it now.
  List<_FakeCase> _cases() {
    final now = _now().toUtc();
    final seeds = <_Seed>[];
    var index = 0;
    for (final queued in [
      ...FakeReportSeed.seed(now),
      for (final registered in _registered.all) registered.item,
    ]) {
      index++;
      switch (queued.itemKind) {
        case AdminReportQueueItemKind.case2:
          final id = queued.caseId;
          final number = queued.caseNumber;
          if (id != null && number != null) {
            seeds.add(_single(queued, id, number, index));
          }
        case AdminReportQueueItemKind.caseGroup:
        case AdminReportQueueItemKind.invitationFile:
          final groupId = queued.caseGroupId;
          if (groupId != null) {
            seeds.addAll(_members(now, queued, groupId, index));
          }
      }
    }
    final items = [for (final seed in seeds) seed.item];
    return [
      for (final seed in seeds)
        _FakeCase(item: seed.item, detail: _detail(now, seed, items)),
    ];
  }

  AdminReportStaffRef? _assigneeOf(_Seed seed) {
    final id = seed.item.caseId;
    if (_assignments.isChanged(id)) return _assignments.assigneeOf(id);
    return seed.assignee;
  }

  _Seed _single(
    AdminReportQueueItem queued,
    String id,
    String number,
    int index,
  ) {
    final triage = _triage.of(id);
    final reply = _replies.of(id);
    final deadlines = _triaged(queued.deadlines, triage);
    return _Seed(
      item: AdminReportCaseListItem(
        caseId: id,
        caseNumber: number,
        caseGroupId: null,
        kind: queued.caseKind,
        status: _appeals.of(id) != null
            ? AdminReportCaseStatus.closed
            : _eventReviews.isDecided(FakeEventReviews.eventIdOf(id))
            ? AdminReportCaseStatus.decided
            : _statusOf(reply, triage, queued),
        outcome: reply?.outcome,
        category: queued.category,
        severity: triage?.severity ?? queued.severity,
        targetType: queued.targetType,
        targetId: _registered.of(id)?.targetId ?? 'fake-target-$id',
        targetTitle: queued.title,
        reporter:
            queued.caseKind == AdminReportCaseKind.guestComplaint ||
                queued.caseKind == AdminReportCaseKind.staffReport ||
                queued.caseKind == AdminReportCaseKind.eventReview
            ? null
            : _reporters[index % _reporters.length],
        targetOwner: _owner(queued.targetType, index),
        isBadFaith: reply?.isBadFaith ?? false,
        createdAt: deadlines.createdAt,
        dueAt: deadlines.legalDueAt,
      ),
      deadlines: deadlines,
      assignee: queued.assignee,
      description:
          _registered.of(id)?.description ??
          _description(queued.caseKind, queued.title),
      evidenceCount: _registered.of(id) != null
          ? 0
          : index == 1
          ? 2
          : (index.isEven ? 1 : 0),
    );
  }

  List<_Seed> _members(
    DateTime now,
    AdminReportQueueItem queued,
    String groupId,
    int index,
  ) {
    final isFile = queued.itemKind == AdminReportQueueItemKind.invitationFile;
    final first = queued.deadlines.createdAt;
    final base = isFile ? (groupId == 'file-2' ? 480 : 470) : 460;
    return [
      for (var i = 0; i < queued.reportsCount; i++)
        _member(
          now,
          queued,
          groupId,
          i,
          first,
          '${base + i}'.padLeft(4, '0'),
          index,
          isFile,
        ),
    ];
  }

  _Seed _member(
    DateTime now,
    AdminReportQueueItem queued,
    String groupId,
    int i,
    DateTime first,
    String number,
    int index,
    bool isFile,
  ) {
    final createdAt = first.add(Duration(hours: i * 3));
    final deadlines = FakeReportSeed.deadlinesFor(
      now,
      createdAt: createdAt,
      legalDueAt: createdAt.add(const Duration(days: 20)),
      targetDueAt: queued.deadlines.targetDueAt == null
          ? null
          : createdAt.add(const Duration(days: 5)),
    );
    final id = 'case-$groupId-${i + 1}';
    final triage = _triage.of(id);
    final reply = _replies.of(id);
    return _Seed(
      item: AdminReportCaseListItem(
        caseId: id,
        caseNumber: 'C-2026-$number',
        caseGroupId: groupId,
        kind: queued.caseKind,
        status: _statusOf(reply, triage, queued),
        outcome: reply?.outcome,
        category: queued.category,
        severity: triage?.severity ?? queued.severity,
        targetType: queued.targetType,
        targetId: 'fake-target-$groupId',
        targetTitle: queued.title,
        reporter: _reporters[(index + i) % _reporters.length],
        targetOwner: _owner(queued.targetType, index),
        isBadFaith: reply?.isBadFaith ?? false,
        createdAt: createdAt,
        dueAt: deadlines.legalDueAt,
      ),
      deadlines: _triaged(deadlines, triage),
      assignee: queued.assignee,
      // A one-tap invitation report has no text.
      description: isFile ? null : _description(queued.caseKind, queued.title),
      evidenceCount: 0,
      group: AdminReportGroupSummary(
        groupId: groupId,
        kind: isFile
            ? AdminReportGroupSummaryKind.invitationSender
            : AdminReportGroupSummaryKind.target,
        status: AdminReportGroupSummaryStatus.open,
        memberCount: queued.reportsCount,
      ),
    );
  }

  /// The status a case has now: answered once a reply was sent, else what
  /// triage left or the seed has.
  static AdminReportCaseStatus _statusOf(
    FakeReplyResult? reply,
    FakeTriageResult? triage,
    AdminReportQueueItem queued,
  ) => reply != null
      ? AdminReportCaseStatus.answered
      : triage?.status ?? queued.status;

  /// [deadlines] after triage: the recomputed target deadline, no triage
  /// deadline any more, the legal deadline untouched.
  static AdminReportDeadlines _triaged(
    AdminReportDeadlines deadlines,
    FakeTriageResult? triage,
  ) => triage == null
      ? deadlines
      : AdminReportDeadlines(
          createdAt: deadlines.createdAt,
          legalDueAt: deadlines.legalDueAt,
          targetDueAt: triage.targetDueAt,
          triageDueAt: null,
          deadlineAlertedAt: deadlines.deadlineAlertedAt,
          overdueAt: deadlines.overdueAt,
          isOverdue: deadlines.isOverdue,
        );

  static PersonRef? _owner(AdminReportTargetType type, int index) =>
      type == AdminReportTargetType.platform
      ? null
      : _owners[index % _owners.length];

  static String? _description(AdminReportCaseKind kind, String title) =>
      switch (kind) {
        AdminReportCaseKind.guestComplaint =>
          'I could not sign in and the rules were unclear to me.',
        AdminReportCaseKind.appeal =>
          'The automated decision was a mistake: my photo is mine.',
        AdminReportCaseKind.eventReview => null,
        AdminReportCaseKind.staffReport =>
          'Opened by staff after a message from the organizer.',
        AdminReportCaseKind.report =>
          'The organizer of "$title" asked for money at the door.',
      };

  AdminReportReply? _replyOf(String caseId) {
    final appeal = _appeals.of(caseId);
    if (appeal != null) {
      return AdminReportReply(
        replyText: appeal.text,
        repliedAt: appeal.repliedAt,
        repliedBy: appeal.repliedBy,
        appealUntil: null,
      );
    }
    final reply = _replies.of(caseId);
    if (reply == null) return null;
    return AdminReportReply(
      replyText: reply.text,
      repliedAt: reply.repliedAt,
      repliedBy: reply.repliedBy,
      appealUntil: reply.appealUntil,
    );
  }

  AdminReportCaseResponse _detail(
    DateTime now,
    _Seed entry,
    List<AdminReportCaseListItem> items,
  ) {
    final item = entry.item;
    final category = item.category;
    final kind = item.kind;
    final reporter = item.reporter;
    final owner = item.targetOwner;
    final received = entry.deadlines.createdAt;
    final assignee = _assigneeOf(entry);
    return AdminReportCaseResponse(
      caseId: item.caseId,
      caseNumber: item.caseNumber,
      kind: kind,
      source: switch (kind) {
        _ when _registered.of(item.caseId) != null =>
          AdminReportCaseResponseSource.staffRegistered,
        AdminReportCaseKind.guestComplaint =>
          AdminReportCaseResponseSource.webForm,
        AdminReportCaseKind.staffReport =>
          AdminReportCaseResponseSource.staffRegistered,
        AdminReportCaseKind.eventReview => AdminReportCaseResponseSource.system,
        _ => AdminReportCaseResponseSource.app,
      },
      status: item.status,
      outcome: item.outcome,
      appealOutcome: _appeals.of(item.caseId)?.outcome,
      category: category == null
          ? null
          : AdminReportCategory(
              code: category,
              name: 'Category ${category.value.toUpperCase()}',
            ),
      severity: item.severity,
      // Staff registration sets the severity itself; any other severity is
      // the category default until a triage (D-39).
      triagedAt:
          _triage.of(item.caseId)?.triagedAt ??
          (kind == AdminReportCaseKind.staffReport ||
                  item.status == AdminReportCaseStatus.triaged
              ? received
              : null),
      severityGuidance: _guidance(item),
      description: entry.description,
      happenedOffline:
          kind == AdminReportCaseKind.report &&
          item.targetType == AdminReportTargetType.user,
      offlineDate: null,
      contactAllowed: reporter != null,
      isDepictedPerson: false,
      isBadFaith: item.isBadFaith,
      reporter: reporter,
      reporterEmail:
          _registered.of(item.caseId)?.reporterEmail ??
          (kind == AdminReportCaseKind.guestComplaint
              ? 'guest@example.test'
              : null),
      target: AdminReportTarget(
        targetType: item.targetType,
        targetId: item.targetId,
        owner: owner,
        snapshot: _snapshot(
          item,
          received,
          eventState: item.kind == AdminReportCaseKind.eventReview
              ? _eventReviews
                    .snapshotStateOf(FakeEventReviews.eventIdOf(item.caseId))
                    .value
              : EventState.published.value,
        ),
      ),
      evidence: [
        for (var i = 0; i < entry.evidenceCount; i++)
          _image('${item.caseId}-evidence-${i + 1}', 'Evidence ${i + 1}'),
      ],
      deadlines: entry.deadlines,
      reviewDueAt: kind == AdminReportCaseKind.eventReview
          ? received.add(const Duration(hours: 24))
          : null,
      assignee: assignee,
      group: entry.group,
      appealSubject: _appealSubject(item),
      reply: _replyOf(item.caseId),
      timeline: [
        AdminReportTimelineEntry(
          status: AdminReportCaseStatus.received,
          occurredAt: received,
          actor: null,
        ),
        if (_appeals.of(item.caseId) case final appeal?)
          AdminReportTimelineEntry(
            status: AdminReportCaseStatus.closed,
            occurredAt: appeal.repliedAt,
            actor: appeal.repliedBy,
          )
        else if (_replies.of(item.caseId) case final reply?)
          AdminReportTimelineEntry(
            status: AdminReportCaseStatus.answered,
            occurredAt: reply.repliedAt,
            actor: reply.repliedBy,
          )
        else if (item.status != AdminReportCaseStatus.received)
          AdminReportTimelineEntry(
            status: item.status,
            occurredAt: received.add(const Duration(hours: 1)),
            actor: _staff.first,
          ),
      ],
      actions: [
        if (item.caseNumber == 'C-2026-0431')
          _actions.withRevert(_interimAction(item, received)),
        if (_suspectedMinorAction(item, received) case final seeded?)
          _actions.withRevert(seeded),
        ..._actions.of(item.caseId),
      ],
      policeReports: _police.of(item.caseId),
      reporterHistory: reporter == null
          ? null
          : _history(reporter.userId, items, byReporter: true),
      targetOwnerHistory: owner == null
          ? null
          : _history(owner.userId, items, byReporter: false),
    );
  }

  /// What the seeded appeal contests: the reply of a case (C-2026-0453), a
  /// moderation decision (C-2026-0451: the interim measure of C-2026-0431,
  /// decided by the admin), the signed-in moderator's own S1 decision
  /// (C-2026-0452) or an automated decision of the appellant (C-2026-0441).
  AdminReportAppealSubject? _appealSubject(AdminReportCaseListItem item) {
    if (item.kind != AdminReportCaseKind.appeal) return null;
    return switch (item.caseNumber) {
      'C-2026-0451' => const AdminReportAppealSubject(
        subjectType: AdminReportAppealSubjectSubjectType.moderationDecision,
        caseId: 'case-C-2026-0431',
        moderationActionId: 'fake-action-case-C-2026-0431',
        automatedDecisionId: null,
        decidedBy: FakeReportSeed.admin,
      ),
      'C-2026-0452' => const AdminReportAppealSubject(
        subjectType: AdminReportAppealSubjectSubjectType.moderationDecision,
        caseId: 'case-C-2026-0412',
        moderationActionId: 'fake-action-case-C-2026-0412',
        automatedDecisionId: null,
        decidedBy: FakeReportSeed.moderator,
      ),
      'C-2026-0453' => const AdminReportAppealSubject(
        subjectType: AdminReportAppealSubjectSubjectType.caseReply,
        caseId: 'case-C-2026-0412',
        moderationActionId: null,
        automatedDecisionId: null,
        decidedBy: FakeReportSeed.admin,
      ),
      _ => AdminReportAppealSubject(
        subjectType: AdminReportAppealSubjectSubjectType.automatedDecision,
        caseId: null,
        moderationActionId: null,
        automatedDecisionId: FakeAppeals.automatedIdOf(
          item.reporter?.userId ?? 'unknown',
          1,
        ),
        decidedBy: null,
      ),
    };
  }

  /// R5: the seeded staff report C-2026-0450 has two actions of its level
  /// within 12 months, so its suggestion is one level higher than the
  /// default; every other case repeats nothing.
  static AdminReportSeverityGuidance _guidance(AdminReportCaseListItem item) {
    if (item.caseNumber == 'C-2026-0450') {
      return const AdminReportSeverityGuidance(
        defaultSeverity: AdminReportSeverity.s2,
        sameLevelActionsLast12Months: 2,
        suggestedSeverity: AdminReportSeverity.s1,
      );
    }
    return AdminReportSeverityGuidance(
      defaultSeverity: item.severity,
      sameLevelActionsLast12Months: 0,
      suggestedSeverity: item.severity,
    );
  }

  static AdminReportPartyHistory _history(
    String userId,
    List<AdminReportCaseListItem> items, {
    required bool byReporter,
  }) {
    final filed = [
      for (final item in items)
        if (item.reporter?.userId == userId) item,
    ];
    final against = [
      for (final item in items)
        if (item.targetOwner?.userId == userId) item,
    ];
    final recent = [...(byReporter ? filed : against)]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return AdminReportPartyHistory(
      userId: userId,
      reportsFiled: filed.length,
      reportsFiledBadFaith: filed.where((item) => item.isBadFaith).length,
      casesAgainst: against.length,
      actionsLast12Months: 0,
      recentCases: recent.take(10).toList(),
    );
  }

  /// The suspension of a suspected minor of a seeded case (Story 202.9):
  /// C-2026-0490 has its 7-day age check running, C-2026-0491 let it expire.
  static AdminReportActionResponse? _suspectedMinorAction(
    AdminReportCaseListItem item,
    DateTime received,
  ) {
    final expired = switch (item.caseNumber) {
      'C-2026-0490' => false,
      'C-2026-0491' => true,
      _ => null,
    };
    if (expired == null) return null;
    final at = received.add(const Duration(hours: 1));
    return AdminReportActionResponse(
      moderationActionId:
          '${FakeCaseActions.suspectedMinorActionPrefix}${item.caseId}',
      caseId: item.caseId,
      groupId: null,
      actorKind: AdminReportActionResponseActorKind.staff,
      actor: _staff.first,
      actionType: AdminReportActionType.suspend,
      restrictionKind: null,
      targetType: AdminReportActionTargetType.user,
      targetId: item.targetOwner?.userId ?? item.targetId ?? '',
      subject: item.targetOwner,
      ruleCode: const AdminReportRuleCode('R2'),
      reason: 'The profile and the messages suggest the user is under 18.',
      severity: item.severity,
      isInterim: false,
      isSuspectedMinor: true,
      ageCheckDueAt: at.add(FakeCaseActions.ageCheckWindow),
      ageCheckOutcome: expired
          ? AdminReportActionResponseAgeCheckOutcome.expired
          : null,
      startsAt: at,
      endsAt: at.add(const Duration(days: 30)),
      appealUntil: null,
      revertsActionId: null,
      revertedByActionId: null,
      automatedDecisionId: null,
      evidenceRef: null,
      authorityOrderRef: null,
      expectedTargetState: null,
      reviewRound: null,
      restoreReason: null,
      rejectedAt: null,
      rejectionReason: null,
      status: AdminReportActionStatus.active,
      createdAt: at,
    );
  }

  static AdminReportActionResponse _interimAction(
    AdminReportCaseListItem item,
    DateTime at,
  ) => AdminReportActionResponse(
    moderationActionId: 'fake-action-${item.caseId}',
    caseId: item.caseId,
    groupId: null,
    actorKind: AdminReportActionResponseActorKind.staff,
    actor: _staff.first,
    actionType: AdminReportActionType.hideProfilePhoto,
    restrictionKind: null,
    targetType: AdminReportActionTargetType.avatar,
    targetId: item.targetId ?? '',
    subject: item.targetOwner,
    ruleCode: const AdminReportRuleCode('R6'),
    reason: 'The photo shows another person.',
    severity: item.severity,
    isInterim: true,
    isSuspectedMinor: false,
    ageCheckDueAt: null,
    ageCheckOutcome: null,
    startsAt: at.add(const Duration(hours: 1)),
    endsAt: null,
    appealUntil: null,
    revertsActionId: null,
    revertedByActionId: null,
    automatedDecisionId: null,
    evidenceRef: null,
    authorityOrderRef: null,
    expectedTargetState: null,
    reviewRound: null,
    restoreReason: null,
    rejectedAt: null,
    rejectionReason: null,
    status: AdminReportActionStatus.active,
    createdAt: at.add(const Duration(hours: 1)),
  );

  static AdminReportTargetSnapshot? _snapshot(
    AdminReportCaseListItem item,
    DateTime at, {
    required String eventState,
  }) {
    final id = item.caseId;
    switch (item.targetType) {
      case AdminReportTargetType.platform:
        return null;
      case AdminReportTargetType.event:
        return AdminReportTargetSnapshot(
          title: item.targetTitle,
          payload: {
            'description': 'An open-air meetup for 12 people.',
            'start_at': at.add(const Duration(days: 3)).toIso8601String(),
            'place': 'Central Park, Almaty',
            'state': eventState,
            'history': [
              {
                'changed_at': at.subtract(const Duration(days: 2)).toString(),
                'summary': 'The start time moved from 18:00 to 19:00.',
              },
            ],
          },
          images: [_image('$id-event', 'Event photo')],
          capturedAt: at,
          isRemoved: false,
        );
      case AdminReportTargetType.user:
        return AdminReportTargetSnapshot(
          title: item.targetTitle,
          payload: {'about': 'Likes board games and long walks.'},
          images: [
            _image('$id-avatar', 'Avatar'),
            _image('$id-cover', 'Cover photo'),
          ],
          capturedAt: at,
          isRemoved: false,
        );
      case AdminReportTargetType.avatar:
      case AdminReportTargetType.coverPhoto:
      case AdminReportTargetType.photo:
        return AdminReportTargetSnapshot(
          title: item.targetTitle,
          payload: const {},
          images: [_image('$id-photo', 'Reported photo')],
          capturedAt: at,
          isRemoved: true,
        );
      case AdminReportTargetType.invitation:
        return AdminReportTargetSnapshot(
          title: item.targetTitle,
          payload: {
            'text': 'Join us tonight, bring a friend.',
            'sender': 'Marat',
            'event_title': 'Rooftop picnic',
          },
          images: const [],
          capturedAt: at,
          isRemoved: false,
        );
      case AdminReportTargetType.message:
        return AdminReportTargetSnapshot(
          title: item.targetTitle,
          payload: {
            'text': 'See you at the entrance.',
            'messages': [
              {
                'sender': 'Askar',
                'text': 'Where do we meet?',
                'sent_at': at.subtract(const Duration(minutes: 5)).toString(),
                'is_reported': false,
              },
              {
                'sender': 'Marat',
                'text': 'See you at the entrance.',
                'sent_at': at.toString(),
                'is_reported': true,
              },
            ],
          },
          images: const [],
          capturedAt: at,
          isRemoved: false,
        );
    }
  }

  static MediaImage _image(String id, String alt) => MediaImage(
    mediaId: 'fake-media-$id',
    url: 'https://media.example.test/signed/$id.jpg?signature=fake',
    altText: alt,
    width: 1200,
    height: 800,
  );
}

/// A seeded case before its detail is built.
class _Seed {
  const _Seed({
    required this.item,
    required this.deadlines,
    required this.assignee,
    required this.description,
    required this.evidenceCount,
    this.group,
  });

  final AdminReportCaseListItem item;
  final AdminReportDeadlines deadlines;
  final AdminReportStaffRef? assignee;
  final String? description;
  final int evidenceCount;
  final AdminReportGroupSummary? group;
}

/// A seeded case as a list row and as an opened case.
class _FakeCase {
  const _FakeCase({required this.item, required this.detail});

  final AdminReportCaseListItem item;
  final AdminReportCaseResponse detail;
}
