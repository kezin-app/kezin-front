import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_deadlines.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/data/mappers/appeal_mapper.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_snapshot_reader.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';

extension CasePageMapper on api.AdminReportCasePageResponse {
  CaseListPage toEntity() => CaseListPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}

extension CaseListItemMapper on api.AdminReportCaseListItem {
  CaseListItem toEntity() => CaseListItem(
    caseId: caseId,
    caseNumber: caseNumber,
    caseGroupId: caseGroupId,
    kind: kind.toEntity(),
    status: status.toEntity(),
    outcome: outcome?.toEntity(),
    categoryCode: category?.value,
    severity: severity?.toEntity(),
    targetType: targetType.toEntity(),
    targetTitle: targetTitle,
    reporter: reporter?.toEntity(),
    targetOwner: targetOwner?.toEntity(),
    isBadFaith: isBadFaith,
    createdAt: createdAt,
    dueAt: dueAt,
  );
}

extension CaseDetailMapper on api.AdminReportCaseResponse {
  CaseDetail toEntity() {
    final guidance = severityGuidance;
    final cat = category;
    return CaseDetail(
      caseId: caseId,
      caseNumber: caseNumber,
      kind: kind.toEntity(),
      source: switch (source) {
        api.AdminReportCaseResponseSource.app => CaseSource.app,
        api.AdminReportCaseResponseSource.webForm => CaseSource.webForm,
        api.AdminReportCaseResponseSource.staffRegistered =>
          CaseSource.staffRegistered,
        api.AdminReportCaseResponseSource.system => CaseSource.system,
      },
      status: status.toEntity(),
      outcome: outcome?.toEntity(),
      category: cat == null
          ? null
          : CaseCategory(code: cat.code.value, name: cat.name),
      severity: severity?.toEntity(),
      triagedAt: triagedAt,
      severityGuidance: CaseSeverityGuidance(
        defaultSeverity: guidance.defaultSeverity?.toEntity(),
        sameLevelActionsLast12Months: guidance.sameLevelActionsLast12Months,
        suggestedSeverity: guidance.suggestedSeverity?.toEntity(),
      ),
      description: description,
      happenedOffline: happenedOffline,
      offlineDate: offlineDate,
      contactAllowed: contactAllowed,
      isDepictedPerson: isDepictedPerson,
      isBadFaith: isBadFaith,
      reporter: reporter?.toEntity(),
      reporterEmail: reporterEmail,
      target: target.toEntity(),
      evidence: [for (final image in evidence) image.toEntity()],
      deadlines: deadlines.toEntity(),
      reviewDueAt: reviewDueAt,
      assignee: assignee?.toEntity(),
      group: group?.toEntity(),
      reply: reply?.toEntity(),
      timeline: [
        for (final step in timeline)
          CaseTimelineStep(
            status: step.status.toEntity(),
            occurredAt: step.occurredAt,
            actor: step.actor?.toEntity(),
          ),
      ],
      actions: [for (final action in actions) action.toEntity()],
      policeReports: [for (final report in policeReports) report.toEntity()],
      reporterHistory: reporterHistory?.toEntity(),
      targetOwnerHistory: targetOwnerHistory?.toEntity(),
      appealSubject: appealSubject?.toEntity(),
      appealOutcome: appealOutcome?.toEntity(),
    );
  }
}

extension CasePoliceReportMapper on api.AdminReportPoliceReport {
  PoliceReport toEntity() => PoliceReport(
    id: policeReportId,
    caseId: caseId,
    reference: policeReportRef,
    reportedAt: reportedAt,
    note: note,
    recordedBy: recordedBy.toEntity(),
    recordedAt: recordedAt,
  );
}

extension CaseStaffRefMapper on api.AdminReportStaffRef {
  ReportStaffRef toEntity() =>
      ReportStaffRef(userId: userId, displayName: displayName);
}

extension CasePersonMapper on api.PersonRef {
  CasePerson toEntity() => CasePerson(
    userId: userId,
    displayName: displayName,
    isDeleted: isDeleted,
    avatarUrl: avatar?.url,
  );
}

extension CaseImageMapper on api.MediaImage {
  CaseImage toEntity() =>
      CaseImage(url: url, width: width, height: height, altText: altText);
}

extension CaseDeadlinesMapper on api.AdminReportDeadlines {
  ReportDeadlines toEntity() => ReportDeadlines(
    createdAt: createdAt,
    legalDueAt: legalDueAt,
    targetDueAt: targetDueAt,
    triageDueAt: triageDueAt,
    deadlineAlertedAt: deadlineAlertedAt,
    overdueAt: overdueAt,
    isOverdue: isOverdue,
  );
}

extension CaseTargetMapper on api.AdminReportTarget {
  CaseTarget toEntity() {
    final shot = snapshot;
    return CaseTarget(
      type: targetType.toEntity(),
      id: targetId,
      owner: owner?.toEntity(),
      snapshot: shot == null
          ? null
          : CaseTargetSnapshot(
              title: shot.title,
              details: CaseSnapshotReader.read(shot.payload),
              images: [for (final image in shot.images) image.toEntity()],
              capturedAt: shot.capturedAt,
              isRemoved: shot.isRemoved,
            ),
    );
  }
}

extension CaseGroupMapper on api.AdminReportGroupSummary {
  CaseGroupSummary toEntity() => CaseGroupSummary(
    groupId: groupId,
    kind: switch (kind) {
      api.AdminReportGroupSummaryKind.target => CaseGroupKind.target,
      api.AdminReportGroupSummaryKind.invitationSender =>
        CaseGroupKind.invitationSender,
    },
    status: switch (status) {
      api.AdminReportGroupSummaryStatus.open => CaseGroupStatus.open,
      api.AdminReportGroupSummaryStatus.decided => CaseGroupStatus.decided,
      api.AdminReportGroupSummaryStatus.replied => CaseGroupStatus.replied,
      api.AdminReportGroupSummaryStatus.closed => CaseGroupStatus.closed,
    },
    memberCount: memberCount,
  );
}

extension CaseReplyMapper on api.AdminReportReply {
  CaseReply toEntity() => CaseReply(
    text: replyText,
    repliedAt: repliedAt,
    repliedBy: repliedBy.toEntity(),
    appealUntil: appealUntil,
  );
}

extension CaseActionMapper on api.AdminReportActionResponse {
  CaseAction toEntity() => CaseAction(
    id: moderationActionId,
    caseId: caseId,
    type: switch (actionType) {
      api.AdminReportActionType.approveEvent => CaseActionType.approveEvent,
      api.AdminReportActionType.declineEvent => CaseActionType.declineEvent,
      api.AdminReportActionType.hideContent => CaseActionType.hideContent,
      api.AdminReportActionType.removeContent => CaseActionType.removeContent,
      api.AdminReportActionType.hideProfilePhoto =>
        CaseActionType.hideProfilePhoto,
      api.AdminReportActionType.unpublishEvent => CaseActionType.unpublishEvent,
      api.AdminReportActionType.cancelEvent => CaseActionType.cancelEvent,
      api.AdminReportActionType.warn => CaseActionType.warn,
      api.AdminReportActionType.restrict => CaseActionType.restrict,
      api.AdminReportActionType.suspend => CaseActionType.suspend,
      api.AdminReportActionType.ban => CaseActionType.ban,
      api.AdminReportActionType.restore => CaseActionType.restore,
      api.AdminReportActionType.liftAutomatedDecision =>
        CaseActionType.liftAutomatedDecision,
    },
    status: switch (status) {
      api.AdminReportActionStatus.scheduled => CaseActionStatus.scheduled,
      api.AdminReportActionStatus.active => CaseActionStatus.active,
      api.AdminReportActionStatus.ended => CaseActionStatus.ended,
      api.AdminReportActionStatus.reverted => CaseActionStatus.reverted,
    },
    isInterim: isInterim,
    ruleCode: ruleCode?.value,
    reason: reason,
    severity: severity?.toEntity(),
    actor: actor?.toEntity(),
    createdAt: createdAt,
    targetType: switch (targetType) {
      api.AdminReportActionTargetType.event => ReportTargetType.event,
      api.AdminReportActionTargetType.user => ReportTargetType.user,
      api.AdminReportActionTargetType.avatar => ReportTargetType.avatar,
      api.AdminReportActionTargetType.coverPhoto => ReportTargetType.coverPhoto,
      api.AdminReportActionTargetType.message => ReportTargetType.message,
      api.AdminReportActionTargetType.photo => ReportTargetType.photo,
      api.AdminReportActionTargetType.invitation => ReportTargetType.invitation,
    },
    targetId: targetId,
    restrictionKind: switch (restrictionKind) {
      api.AdminReportRestrictionKind.noPublicEventCreation =>
        CaseRestrictionKind.noPublicEventCreation,
      api.AdminReportRestrictionKind.approvalOnlyJoining =>
        CaseRestrictionKind.approvalOnlyJoining,
      api.AdminReportRestrictionKind.invitationCooldown =>
        CaseRestrictionKind.invitationCooldown,
      null => null,
    },
    startsAt: startsAt,
    endsAt: endsAt,
    revertsActionId: revertsActionId,
    evidenceRef: evidenceRef,
    authorityOrderRef: authorityOrderRef,
    rejectedAt: rejectedAt,
    isSuspectedMinor: isSuspectedMinor,
    ageCheckDueAt: ageCheckDueAt,
    ageCheckOutcome: switch (ageCheckOutcome) {
      api.AdminReportActionResponseAgeCheckOutcome.confirmedMinor =>
        AgeCheckOutcome.confirmedMinor,
      api.AdminReportActionResponseAgeCheckOutcome.refuted =>
        AgeCheckOutcome.refuted,
      api.AdminReportActionResponseAgeCheckOutcome.expired =>
        AgeCheckOutcome.expired,
      null => null,
    },
  );
}

extension CasePartyHistoryMapper on api.AdminReportPartyHistory {
  CasePartyHistory toEntity() => CasePartyHistory(
    userId: userId,
    reportsFiled: reportsFiled,
    reportsFiledBadFaith: reportsFiledBadFaith,
    casesAgainst: casesAgainst,
    actionsLast12Months: actionsLast12Months,
  );
}

extension CaseOutcomeMapper on api.AdminReportOutcome {
  CaseOutcome toEntity() => switch (this) {
    api.AdminReportOutcome.actionTaken => CaseOutcome.actionTaken,
    api.AdminReportOutcome.noViolationFound => CaseOutcome.noViolationFound,
  };
}

extension CaseKindMapper on api.AdminReportCaseKind {
  ReportCaseKind toEntity() => switch (this) {
    api.AdminReportCaseKind.report => ReportCaseKind.report,
    api.AdminReportCaseKind.appeal => ReportCaseKind.appeal,
    api.AdminReportCaseKind.guestComplaint => ReportCaseKind.guestComplaint,
    api.AdminReportCaseKind.eventReview => ReportCaseKind.eventReview,
    api.AdminReportCaseKind.staffReport => ReportCaseKind.staffReport,
  };
}

extension CaseSeverityMapper on api.AdminReportSeverity {
  ReportSeverity toEntity() => switch (this) {
    api.AdminReportSeverity.s1 => ReportSeverity.s1,
    api.AdminReportSeverity.s2 => ReportSeverity.s2,
    api.AdminReportSeverity.s3 => ReportSeverity.s3,
    api.AdminReportSeverity.s4 => ReportSeverity.s4,
  };
}

extension CaseSeverityToApiMapper on ReportSeverity {
  api.AdminReportSeverity toApi() => switch (this) {
    ReportSeverity.s1 => api.AdminReportSeverity.s1,
    ReportSeverity.s2 => api.AdminReportSeverity.s2,
    ReportSeverity.s3 => api.AdminReportSeverity.s3,
    ReportSeverity.s4 => api.AdminReportSeverity.s4,
  };
}

extension CaseStatusMapper on api.AdminReportCaseStatus {
  ReportCaseStatus toEntity() => switch (this) {
    api.AdminReportCaseStatus.received => ReportCaseStatus.received,
    api.AdminReportCaseStatus.triaged => ReportCaseStatus.triaged,
    api.AdminReportCaseStatus.decided => ReportCaseStatus.decided,
    api.AdminReportCaseStatus.answered => ReportCaseStatus.answered,
    api.AdminReportCaseStatus.appealed => ReportCaseStatus.appealed,
    api.AdminReportCaseStatus.closed => ReportCaseStatus.closed,
  };
}

extension CaseTargetTypeMapper on api.AdminReportTargetType {
  ReportTargetType toEntity() => switch (this) {
    api.AdminReportTargetType.event => ReportTargetType.event,
    api.AdminReportTargetType.user => ReportTargetType.user,
    api.AdminReportTargetType.avatar => ReportTargetType.avatar,
    api.AdminReportTargetType.coverPhoto => ReportTargetType.coverPhoto,
    api.AdminReportTargetType.message => ReportTargetType.message,
    api.AdminReportTargetType.invitation => ReportTargetType.invitation,
    api.AdminReportTargetType.platform => ReportTargetType.platform,
    api.AdminReportTargetType.photo => ReportTargetType.photo,
  };
}
