import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';

extension InvitationFileMapper on api.AdminReportInvitationFileResponse {
  InvitationFile toEntity() => InvitationFile(
    groupId: groupId,
    status: switch (status) {
      api.AdminReportInvitationFileResponseStatus.open =>
        InvitationFileStatus.open,
      api.AdminReportInvitationFileResponseStatus.decided =>
        InvitationFileStatus.decided,
      api.AdminReportInvitationFileResponseStatus.replied =>
        InvitationFileStatus.replied,
      api.AdminReportInvitationFileResponseStatus.closed =>
        InvitationFileStatus.closed,
    },
    decision: switch (decision) {
      api.AdminReportInvitationFileResponseDecision.noViolation =>
        InvitationFileDecision.noViolation,
      api.AdminReportInvitationFileResponseDecision.warning =>
        InvitationFileDecision.warning,
      api.AdminReportInvitationFileResponseDecision.invitationCooldown =>
        InvitationFileDecision.invitationCooldown,
      null => null,
    },
    sender: sender.toEntity(),
    openedAt: openedAt,
    decidedAt: decidedAt,
    closedAt: closedAt,
    nearestDueAt: nearestDueAt,
    isOverdue: isOverdue,
    reports: [for (final report in reports) report.toEntity()],
    history: senderHistory.toEntity(),
    earlierRestrictions: [
      for (final action in earlierRestrictions) action.toEntity(),
    ],
  );
}

extension InvitationFileReportMapper on api.AdminReportInvitationFileReport {
  InvitationFileReport toEntity() => InvitationFileReport(
    caseId: caseId,
    caseNumber: caseNumber,
    reporter: reporter?.toEntity(),
    invitationId: invitationId,
    eventTitle: event?.title,
    createdAt: createdAt,
    dueAt: dueAt,
    status: status.toEntity(),
  );
}

extension SenderHistoryMapper on api.AdminReportSenderHistory {
  SenderHistory toEntity() => SenderHistory(
    sentTotal: sentTotal,
    sentLast30Days: sentLast30Days,
    reportedLast30Days: reportedLast30Days,
    cooldowns: [for (final cooldown in cooldowns) cooldown.toEntity()],
  );
}

extension SenderCooldownMapper on api.AdminReportCooldown {
  SenderCooldown toEntity() => SenderCooldown(
    id: cooldownId,
    source: switch (source) {
      api.AdminReportCooldownSource.automated => SenderCooldownSource.automated,
      api.AdminReportCooldownSource.moderator => SenderCooldownSource.moderator,
    },
    active: active,
    appliedAt: appliedAt,
    until: until,
  );
}

extension InvitationFileResolutionMapper on InvitationFileResolution {
  api.AdminReportInvitationFileResolveRequest toApi() =>
      api.AdminReportInvitationFileResolveRequest(
        decision: switch (decision) {
          InvitationFileDecision.noViolation =>
            api.AdminReportInvitationFileResolveRequestDecision.noViolation,
          InvitationFileDecision.warning =>
            api.AdminReportInvitationFileResolveRequestDecision.warning,
          InvitationFileDecision.invitationCooldown =>
            api
                .AdminReportInvitationFileResolveRequestDecision
                .invitationCooldown,
        },
        ruleCode: switch (ruleCode) {
          final code? => api.AdminReportRuleCode(code),
          null => null,
        },
        reason: reason,
        cooldownDays: cooldownDays,
        templateId: templateId,
      );
}
