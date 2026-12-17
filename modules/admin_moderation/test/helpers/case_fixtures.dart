import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_deadlines.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';

import 'queue_fixtures.dart';

const reporterPerson = CasePerson(
  userId: 'user-reporter',
  displayName: 'Aigerim',
  isDeleted: false,
);

const ownerPerson = CasePerson(
  userId: 'user-owner',
  displayName: 'Askar',
  isDeleted: false,
);

const moderatorRef = ReportStaffRef(
  userId: 'staff-1',
  displayName: 'Moderator',
);

CaseImage caseImage(String id) => CaseImage(
  url: 'https://media.example.test/signed/$id.jpg',
  width: 1200,
  height: 800,
  altText: 'Image $id',
);

/// An opened case; every part has a default a test overrides.
CaseDetail caseDetail({
  String id = 'case-1',
  ReportCaseKind kind = ReportCaseKind.report,
  ReportCaseStatus status = ReportCaseStatus.received,
  ReportTargetType targetType = ReportTargetType.event,
  CaseTargetSnapshot? snapshot,
  bool noSnapshot = false,
  CasePerson? owner = ownerPerson,
  CasePerson? reporter = reporterPerson,
  String? reporterEmail,
  String? description = 'The organizer asked for money at the door.',
  bool overdue = false,
  bool alerted = false,
  ReportStaffRef? assignee,
  CaseGroupSummary? group,
  List<CaseImage> evidence = const [],
  List<CaseAction> actions = const [],
  CaseReply? reply,
  List<CaseTimelineStep>? timeline,
  CasePartyHistory? reporterHistory,
  CasePartyHistory? ownerHistory,
  DateTime? reviewDueAt,
  ReportSeverity? severity = ReportSeverity.s2,
  // Whether staff set [severity]; by default every case past "received".
  bool? triaged,
  CaseOutcome? outcome,
  AppealSubject? appealSubject,
  AppealOutcome? appealOutcome,
  List<PoliceReport> policeReports = const [],
}) => CaseDetail(
  caseId: id,
  caseNumber: 'C-$id',
  kind: kind,
  source: CaseSource.app,
  status: status,
  outcome: outcome,
  category: const CaseCategory(code: 'r3', name: 'R3'),
  severity: severity,
  triagedAt: (triaged ?? status != ReportCaseStatus.received)
      ? fixtureNow.subtract(const Duration(days: 9))
      : null,
  severityGuidance: const CaseSeverityGuidance(
    defaultSeverity: ReportSeverity.s2,
    sameLevelActionsLast12Months: 1,
    suggestedSeverity: ReportSeverity.s1,
  ),
  description: description,
  happenedOffline: true,
  offlineDate: '2026-11-20',
  contactAllowed: true,
  isDepictedPerson: false,
  isBadFaith: false,
  reporter: reporter,
  reporterEmail: reporterEmail,
  target: CaseTarget(
    type: targetType,
    id: 'target-1',
    owner: owner,
    snapshot: noSnapshot
        ? null
        : snapshot ??
              CaseTargetSnapshot(
                title: 'Sunset yoga',
                details: CaseSnapshotDetails.empty,
                images: const [],
                capturedAt: fixtureNow.subtract(const Duration(days: 1)),
                isRemoved: false,
              ),
  ),
  evidence: evidence,
  deadlines: ReportDeadlines(
    createdAt: fixtureNow.subtract(const Duration(days: 10)),
    legalDueAt: fixtureNow.add(Duration(days: overdue ? -2 : 4)),
    targetDueAt: fixtureNow.add(const Duration(days: 1)),
    deadlineAlertedAt: alerted || overdue
        ? fixtureNow.subtract(const Duration(days: 1))
        : null,
    overdueAt: overdue ? fixtureNow.subtract(const Duration(days: 2)) : null,
    isOverdue: overdue,
  ),
  reviewDueAt: reviewDueAt,
  assignee: assignee,
  group: group,
  reply: reply,
  timeline:
      timeline ??
      [
        CaseTimelineStep(
          status: ReportCaseStatus.received,
          occurredAt: fixtureNow.subtract(const Duration(days: 10)),
        ),
      ],
  actions: actions,
  reporterHistory: reporterHistory,
  targetOwnerHistory: ownerHistory,
  appealSubject: appealSubject,
  appealOutcome: appealOutcome,
  policeReports: policeReports,
);

CaseTargetSnapshot snapshotOf(
  CaseSnapshotDetails details, {
  List<CaseImage> images = const [],
  bool removed = false,
}) => CaseTargetSnapshot(
  title: 'Snapshot title',
  details: details,
  images: images,
  capturedAt: fixtureNow.subtract(const Duration(days: 1)),
  isRemoved: removed,
);

OpenedCase openedCase(
  CaseDetail detail, {
  bool canAssign = true,
  bool canTriage = true,
  bool canAct = true,
  List<ReportStaffRef> staff = const [],
}) => OpenedCase(
  detail: detail,
  canAssign: canAssign,
  canTriage: canTriage,
  canAct: canAct,
  assignableStaff: staff,
);

CaseListItem caseListItem(
  String id, {
  CasePerson? reporter = reporterPerson,
  String? groupId,
  Duration dueIn = const Duration(days: 5),
}) => CaseListItem(
  caseId: 'case-$id',
  caseNumber: 'C-$id',
  caseGroupId: groupId,
  kind: ReportCaseKind.report,
  status: ReportCaseStatus.received,
  targetType: ReportTargetType.event,
  targetTitle: 'Title $id',
  severity: ReportSeverity.s3,
  reporter: reporter,
  isBadFaith: false,
  createdAt: fixtureNow.subtract(const Duration(days: 3)),
  dueAt: fixtureNow.add(dueIn),
);

CaseListPage caseListPage(
  List<CaseListItem> items, {
  int page = 1,
  int totalPages = 1,
  int? totalItems,
}) => CaseListPage(
  items: items,
  page: page,
  totalPages: totalPages,
  totalItems: totalItems ?? items.length,
);

/// An earlier action on a case; every part has a default a test overrides.
CaseAction caseAction({
  String id = 'action-1',
  CaseActionType type = CaseActionType.hideContent,
  CaseActionStatus status = CaseActionStatus.active,
  bool isInterim = false,
  String? ruleCode,
  String? reason,
  ReportTargetType? targetType = ReportTargetType.event,
  String? targetId = 'target-1',
  CaseRestrictionKind? restrictionKind,
  DateTime? startsAt,
  DateTime? endsAt,
  String? revertsActionId,
  String? evidenceRef,
  String? authorityOrderRef,
  DateTime? rejectedAt,
  ReportStaffRef? actor = moderatorRef,
  bool isSuspectedMinor = false,
  DateTime? ageCheckDueAt,
  AgeCheckOutcome? ageCheckOutcome,
}) => CaseAction(
  id: id,
  type: type,
  status: status,
  isInterim: isInterim,
  ruleCode: ruleCode,
  reason: reason,
  actor: actor,
  createdAt: fixtureNow,
  targetType: targetType,
  targetId: targetId,
  restrictionKind: restrictionKind,
  startsAt: startsAt,
  endsAt: endsAt,
  revertsActionId: revertsActionId,
  evidenceRef: evidenceRef,
  authorityOrderRef: authorityOrderRef,
  rejectedAt: rejectedAt,
  isSuspectedMinor: isSuspectedMinor,
  ageCheckDueAt: ageCheckDueAt,
  ageCheckOutcome: ageCheckOutcome,
);

/// An appeal case: appealed, with a moderation decision of another
/// moderator as its subject; every part has a default a test overrides.
CaseDetail appealCase({
  ReportCaseStatus status = ReportCaseStatus.appealed,
  AppealSubject? subject = const AppealSubject(
    type: AppealSubjectType.moderationDecision,
    caseId: 'case-original',
    moderationActionId: 'action-9',
    decidedBy: ReportStaffRef(userId: 'staff-2', displayName: 'Admin'),
  ),
  AppealOutcome? outcome,
  CaseReply? reply,
  bool overdue = false,
  String? description = 'The decision was a mistake.',
}) => caseDetail(
  id: 'appeal-1',
  kind: ReportCaseKind.appeal,
  status: status,
  appealSubject: subject,
  appealOutcome: outcome,
  reply: reply,
  overdue: overdue,
  description: description,
  severity: ReportSeverity.s3,
);
