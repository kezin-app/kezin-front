import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_deadlines.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:equatable/equatable.dart';

/// The report category with the server's localized name.
final class CaseCategory extends Equatable {
  const CaseCategory({required this.code, required this.name});

  /// `r1` to `r17`.
  final String code;
  final String name;

  @override
  List<Object?> get props => [code, name];
}

/// The advisory severity of the repetition rule (BRQ-13 R5).
final class CaseSeverityGuidance extends Equatable {
  const CaseSeverityGuidance({
    required this.sameLevelActionsLast12Months,
    this.defaultSeverity,
    this.suggestedSeverity,
  });

  final ReportSeverity? defaultSeverity;
  final int sameLevelActionsLast12Months;
  final ReportSeverity? suggestedSeverity;

  @override
  List<Object?> get props => [
    defaultSeverity,
    sameLevelActionsLast12Months,
    suggestedSeverity,
  ];
}

/// A status the case entered, with who moved it (null: the system).
final class CaseTimelineStep extends Equatable {
  const CaseTimelineStep({
    required this.status,
    required this.occurredAt,
    this.actor,
  });

  final ReportCaseStatus status;
  final DateTime occurredAt;
  final ReportStaffRef? actor;

  @override
  List<Object?> get props => [status, occurredAt, actor];
}

/// The reply sent to the reporter (`AdminReportReply`).
final class CaseReply extends Equatable {
  const CaseReply({
    required this.text,
    required this.repliedAt,
    required this.repliedBy,
    this.appealUntil,
  });

  final String text;
  final DateTime repliedAt;
  final ReportStaffRef repliedBy;
  final DateTime? appealUntil;

  @override
  List<Object?> get props => [text, repliedAt, repliedBy, appealUntil];
}

/// The case group the case belongs to (`AdminReportGroupSummary`).
final class CaseGroupSummary extends Equatable {
  const CaseGroupSummary({
    required this.groupId,
    required this.kind,
    required this.status,
    required this.memberCount,
  });

  final String groupId;
  final CaseGroupKind kind;
  final CaseGroupStatus status;
  final int memberCount;

  @override
  List<Object?> get props => [groupId, kind, status, memberCount];
}

/// An earlier moderation action on the case: an immutable record, with no
/// edit or delete (BRQ-13 R6).
final class CaseAction extends Equatable {
  const CaseAction({
    required this.id,
    required this.type,
    required this.status,
    required this.isInterim,
    required this.createdAt,
    this.ruleCode,
    this.reason,
    this.severity,
    this.actor,
    this.targetType,
    this.targetId,
    this.restrictionKind,
    this.startsAt,
    this.endsAt,
    this.revertsActionId,
    this.evidenceRef,
    this.authorityOrderRef,
    this.rejectedAt,
    this.isSuspectedMinor = false,
    this.ageCheckDueAt,
    this.ageCheckOutcome,
    this.caseId,
  });

  /// The case the action was applied on; null for one without a case.
  final String? caseId;

  final String id;
  final CaseActionType type;
  final CaseActionStatus status;
  final bool isInterim;

  /// `P1` to `P19` or `R1` to `R17`.
  final String? ruleCode;
  final String? reason;
  final ReportSeverity? severity;

  /// Null for a system action.
  final ReportStaffRef? actor;
  final DateTime createdAt;

  /// What the action was applied to (the content, the event or the user).
  final ReportTargetType? targetType;
  final String? targetId;

  /// Set for a restriction.
  final CaseRestrictionKind? restrictionKind;

  /// When the effect starts; later than [createdAt] for a scheduled ban
  /// (BRQ-13 A5).
  final DateTime? startsAt;

  /// When a restriction or suspension ends; null for the open-ended.
  final DateTime? endsAt;

  /// The earlier action a restore reverts.
  final String? revertsActionId;
  final String? evidenceRef;
  final String? authorityOrderRef;

  /// Set when the owner module did not apply the action because the target
  /// changed meanwhile.
  final DateTime? rejectedAt;

  /// A suspension of a suspected minor, with a 7-day age check (BRQ-13 A7,
  /// BRQ-01 A15).
  final bool isSuspectedMinor;

  /// When the age check ends without a decision; the server's time (the
  /// client counts none).
  final DateTime? ageCheckDueAt;

  /// How the age check ended; null while it runs.
  final AgeCheckOutcome? ageCheckOutcome;

  /// Whether the age check of this suspension still waits for a decision.
  /// The server stays the authority (`ADMIN_REPORT_AGE_CHECK_NOT_PENDING`).
  bool get isAgeCheckPending =>
      isSuspectedMinor &&
      ageCheckOutcome == null &&
      status == CaseActionStatus.active;

  /// Whether a restore can still revert this action: it is in effect or
  /// scheduled and is a measure, not a restore, a decision on an event
  /// review, a lifted decision or a warning (BRQ-13 A10). While its age
  /// check runs a suspension is decided by the age check, not restored
  /// (BRQ-13 A7). The server stays the authority
  /// (`ADMIN_REPORT_ACTION_NOT_REVERTIBLE`).
  bool get isRevertible =>
      rejectedAt == null &&
      !isAgeCheckPending &&
      (status == CaseActionStatus.active ||
          status == CaseActionStatus.scheduled) &&
      switch (type) {
        CaseActionType.restore ||
        CaseActionType.approveEvent ||
        CaseActionType.declineEvent ||
        CaseActionType.liftAutomatedDecision ||
        CaseActionType.warn => false,
        _ => true,
      };

  @override
  List<Object?> get props => [
    id,
    type,
    status,
    isInterim,
    ruleCode,
    reason,
    severity,
    actor,
    createdAt,
    targetType,
    targetId,
    restrictionKind,
    startsAt,
    endsAt,
    revertsActionId,
    evidenceRef,
    authorityOrderRef,
    rejectedAt,
    isSuspectedMinor,
    ageCheckDueAt,
    ageCheckOutcome,
    caseId,
  ];
}

/// How often a party appears in cases (`AdminReportPartyHistory`).
final class CasePartyHistory extends Equatable {
  const CasePartyHistory({
    required this.userId,
    required this.reportsFiled,
    required this.reportsFiledBadFaith,
    required this.casesAgainst,
    required this.actionsLast12Months,
  });

  final String userId;
  final int reportsFiled;
  final int reportsFiledBadFaith;
  final int casesAgainst;
  final int actionsLast12Months;

  @override
  List<Object?> get props => [
    userId,
    reportsFiled,
    reportsFiledBadFaith,
    casesAgainst,
    actionsLast12Months,
  ];
}

/// An opened case (`AdminReportCaseResponse`, BRQ-13 S1 step 3): the target
/// as it was reported, the reporter's text and evidence, the deadlines as
/// the server sent them (the client computes none), the timeline, earlier
/// actions and the reply.
final class CaseDetail extends Equatable {
  const CaseDetail({
    required this.caseId,
    required this.caseNumber,
    required this.kind,
    required this.source,
    required this.status,
    required this.severityGuidance,
    required this.happenedOffline,
    required this.contactAllowed,
    required this.isDepictedPerson,
    required this.isBadFaith,
    required this.target,
    required this.evidence,
    required this.deadlines,
    required this.timeline,
    required this.actions,
    this.outcome,
    this.category,
    this.severity,
    this.triagedAt,
    this.description,
    this.offlineDate,
    this.reporter,
    this.reporterEmail,
    this.reviewDueAt,
    this.assignee,
    this.group,
    this.reply,
    this.reporterHistory,
    this.targetOwnerHistory,
    this.appealSubject,
    this.appealOutcome,
    this.policeReports = const [],
  });

  final String caseId;
  final String caseNumber;
  final ReportCaseKind kind;
  final CaseSource source;
  final ReportCaseStatus status;
  final CaseOutcome? outcome;
  final CaseCategory? category;
  final ReportSeverity? severity;

  /// When staff set the severity. Null while [severity] is only the default
  /// of the category (D-39).
  final DateTime? triagedAt;
  final CaseSeverityGuidance severityGuidance;

  /// The reporter's text; null for a one-tap invitation report.
  final String? description;
  final bool happenedOffline;
  final String? offlineDate;
  final bool contactAllowed;
  final bool isDepictedPerson;
  final bool isBadFaith;
  final CasePerson? reporter;

  /// Guest complaints only.
  final String? reporterEmail;
  final CaseTarget target;
  final List<CaseImage> evidence;
  final ReportDeadlines deadlines;
  final DateTime? reviewDueAt;
  final ReportStaffRef? assignee;
  final CaseGroupSummary? group;
  final CaseReply? reply;
  final List<CaseTimelineStep> timeline;
  final List<CaseAction> actions;

  /// The police reports recorded on the case, oldest first; immutable
  /// records (BRQ-13 A9, R6).
  final List<PoliceReport> policeReports;
  final CasePartyHistory? reporterHistory;
  final CasePartyHistory? targetOwnerHistory;

  /// What an `appeal` case contests; null for any other kind.
  final AppealSubject? appealSubject;

  /// How the appeal was decided; null until it is.
  final AppealOutcome? appealOutcome;

  /// Whether the case is an appeal or an objection to an automated decision
  /// (the contract has one kind for both).
  bool get isAppeal => kind == ReportCaseKind.appeal;

  /// Whether the appeal can still be decided: an appeal with no outcome and
  /// no reply that is not answered or closed (BRQ-13 A10, 4.6). The server
  /// stays the authority (`ADMIN_REPORT_NOT_AN_APPEAL`,
  /// `ADMIN_REPORT_CASE_CLOSED`).
  bool get canDecideAppeal =>
      isAppeal &&
      appealOutcome == null &&
      reply == null &&
      status != ReportCaseStatus.answered &&
      status != ReportCaseStatus.closed;

  /// Whether the case is over: its reply or decision was sent, so no
  /// deadline runs any more. A review or staff case has no reply, so
  /// `decided` ends it (actions are still possible). An `appeal` case in
  /// status `appealed` still waits for its decision.
  bool get isFinished =>
      status == ReportCaseStatus.answered ||
      status == ReportCaseStatus.closed ||
      (status == ReportCaseStatus.appealed && !isAppeal) ||
      (status == ReportCaseStatus.decided && !hasReporter);

  /// Whether somebody reported the case. A pre-publication review is opened
  /// by the system and a staff case by staff, so neither has a reporter.
  bool get hasReporter =>
      kind != ReportCaseKind.eventReview && kind != ReportCaseKind.staffReport;

  /// Whether triage applies and is still open: an event under review is
  /// approved or declined, it gets no severity (BRQ-13 4.6).
  bool get needsTriage => isTriageOpen && kind != ReportCaseKind.eventReview;

  /// Whether staff set the severity. A permanent ban needs it (BRQ-13 A5).
  bool get isSeverityTriaged => triagedAt != null;

  /// Whether staff can set or change the severity: on any case that is not
  /// closed, event reviews and answered cases included (BRQ-13 A5).
  bool get canSetSeverity => status != ReportCaseStatus.closed;

  /// Whether the case still waits for its first triage step: it is received
  /// or triaged (BRQ-13 S1 step 4).
  bool get isTriageOpen =>
      status == ReportCaseStatus.received || status == ReportCaseStatus.triaged;

  /// Whether the case can still get its reasoned reply: a report or a guest
  /// complaint that has no reply yet and is received, triaged or decided
  /// (BRQ-13 S1 step 5; "No violation found" needs no action, so a case need
  /// not be decided first). The server stays the authority
  /// (`ADMIN_REPORT_REPLY_NOT_ALLOWED`).
  bool get canReply =>
      reply == null &&
      (kind == ReportCaseKind.report ||
          kind == ReportCaseKind.guestComplaint) &&
      (status == ReportCaseStatus.received ||
          status == ReportCaseStatus.triaged ||
          status == ReportCaseStatus.decided);

  /// Whether a triaged S1 case still lacks its interim measure (hide
  /// content, suspend pending review): the case stays flagged until an
  /// interim action exists (BRQ-13 S1 step 4). Read from the server's own
  /// actions, so it survives a reload.
  bool get isInterimMeasurePending =>
      status == ReportCaseStatus.triaged &&
      severity == ReportSeverity.s1 &&
      !actions.any(
        (action) =>
            action.isInterim && action.status != CaseActionStatus.reverted,
      );

  @override
  List<Object?> get props => [
    caseId,
    caseNumber,
    kind,
    source,
    status,
    outcome,
    category,
    severity,
    triagedAt,
    severityGuidance,
    description,
    happenedOffline,
    offlineDate,
    contactAllowed,
    isDepictedPerson,
    isBadFaith,
    reporter,
    reporterEmail,
    target,
    evidence,
    deadlines,
    reviewDueAt,
    assignee,
    group,
    reply,
    timeline,
    actions,
    policeReports,
    reporterHistory,
    targetOwnerHistory,
    appealSubject,
    appealOutcome,
  ];
}

/// A case as the screen needs it: the detail plus what the signed-in role
/// may do with it and whom it can be assigned to.
final class OpenedCase extends Equatable {
  const OpenedCase({
    required this.detail,
    required this.canAssign,
    this.canTriage = false,
    this.canAct = false,
    this.assignableStaff = const [],
    this.staffId,
  });

  final CaseDetail detail;

  /// False for Support (read-only, BRQ-13 4.2); the server stays the
  /// authority.
  final bool canAssign;

  /// Whether the signed-in role may set the severity at triage (moderator,
  /// admin, super admin; false for Support, BRQ-13 4.2).
  final bool canTriage;

  /// Whether the signed-in role may apply moderation actions (moderator,
  /// admin, super admin; false for Support, BRQ-13 4.2).
  final bool canAct;

  /// Staff the case can be assigned to besides the signed-in member.
  final List<ReportStaffRef> assignableStaff;

  /// The signed-in staff member.
  final String? staffId;

  bool get isAssignedToMe =>
      staffId != null && detail.assignee?.userId == staffId;

  OpenedCase withDetail(CaseDetail next) => OpenedCase(
    detail: next,
    canAssign: canAssign,
    canTriage: canTriage,
    canAct: canAct,
    assignableStaff: assignableStaff,
    staffId: staffId,
  );

  @override
  List<Object?> get props => [
    staffId,
    detail,
    canAssign,
    canTriage,
    canAct,
    assignableStaff,
  ];
}

/// Whom a case is assigned to.
sealed class CaseAssignee extends Equatable {
  const CaseAssignee();

  @override
  List<Object?> get props => const [];
}

/// The signed-in staff member.
final class CaseAssigneeMe extends CaseAssignee {
  const CaseAssigneeMe();
}

/// Another staff member, by id.
final class CaseAssigneeStaff extends CaseAssignee {
  const CaseAssigneeStaff(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

/// Nobody: the case is unassigned.
final class CaseAssigneeNobody extends CaseAssignee {
  const CaseAssigneeNobody();
}
