import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:equatable/equatable.dart';

/// Where an invitation file stands (the response's `status`).
enum InvitationFileStatus { open, decided, replied, closed }

/// The one decision on an invitation file (BRQ-13 S9 step 3).
enum InvitationFileDecision { noViolation, warning, invitationCooldown }

/// Who started an invitation cooldown (`AdminReportCooldown.source`).
enum SenderCooldownSource { automated, moderator }

/// One report in a file with its own deadline
/// (`AdminReportInvitationFileReport`).
/// The reporter is for staff only, never for the sender (BRQ-13 R15).
final class InvitationFileReport extends Equatable {
  const InvitationFileReport({
    required this.caseId,
    required this.caseNumber,
    required this.invitationId,
    required this.createdAt,
    required this.dueAt,
    required this.status,
    this.reporter,
    this.eventTitle,
  });

  final String caseId;
  final String caseNumber;
  final CasePerson? reporter;
  final String invitationId;
  final String? eventTitle;
  final DateTime createdAt;

  /// 20 calendar days from this reporter's own report, as the server sent it
  /// (BRQ-13 R15, A24).
  final DateTime dueAt;
  final ReportCaseStatus status;

  @override
  List<Object?> get props => [
    caseId,
    caseNumber,
    reporter,
    invitationId,
    eventTitle,
    createdAt,
    dueAt,
    status,
  ];
}

/// An invitation cooldown of the sender (`AdminReportCooldown`).
final class SenderCooldown extends Equatable {
  const SenderCooldown({
    required this.id,
    required this.source,
    required this.active,
    required this.appliedAt,
    required this.until,
  });

  final String id;
  final SenderCooldownSource source;
  final bool active;
  final DateTime appliedAt;
  final DateTime until;

  @override
  List<Object?> get props => [id, source, active, appliedAt, until];
}

/// The sender's invitations as the invitations module counts them
/// (`AdminReportSenderHistory`, BRQ-13 S9 step 2).
final class SenderHistory extends Equatable {
  const SenderHistory({
    required this.sentTotal,
    required this.sentLast30Days,
    required this.reportedLast30Days,
    required this.cooldowns,
  });

  final int sentTotal;
  final int sentLast30Days;
  final int reportedLast30Days;
  final List<SenderCooldown> cooldowns;

  @override
  List<Object?> get props => [
    sentTotal,
    sentLast30Days,
    reportedLast30Days,
    cooldowns,
  ];
}

/// An invitation-report file of one sender
/// (`AdminReportInvitationFileResponse`, BRQ-13 S9): the sender, their
/// invitation history and earlier restrictions and every report with its own
/// deadline. Every deadline and flag is the
/// server's; the client computes none.
final class InvitationFile extends Equatable {
  const InvitationFile({
    required this.groupId,
    required this.status,
    required this.sender,
    required this.openedAt,
    required this.nearestDueAt,
    required this.isOverdue,
    required this.reports,
    required this.history,
    required this.earlierRestrictions,
    this.decision,
    this.decidedAt,
    this.closedAt,
  });

  final String groupId;
  final InvitationFileStatus status;
  final InvitationFileDecision? decision;
  final CasePerson sender;
  final DateTime openedAt;
  final DateTime? decidedAt;
  final DateTime? closedAt;
  final DateTime nearestDueAt;
  final bool isOverdue;
  final List<InvitationFileReport> reports;
  final SenderHistory history;
  final List<CaseAction> earlierRestrictions;

  /// Whether the file waits for its decision.
  bool get isOpen => status == InvitationFileStatus.open;

  /// The cooldown the automatic rule applied on the third report in 30 days
  /// and that is still active (BRQ-13 A25, AC21), or null.
  SenderCooldown? get activeAutomatedCooldown => history.cooldowns
      .where((c) => c.active && c.source == SenderCooldownSource.automated)
      .firstOrNull;

  @override
  List<Object?> get props => [
    groupId,
    status,
    decision,
    sender,
    openedAt,
    decidedAt,
    closedAt,
    nearestDueAt,
    isOverdue,
    reports,
    history,
    earlierRestrictions,
  ];
}

/// A file with what the signed-in role may do with it.
final class OpenedInvitationFile extends Equatable {
  const OpenedInvitationFile({required this.file, required this.canAct});

  final InvitationFile file;

  /// False for Support (read-only, BRQ-13 4.2); the server stays the
  /// authority.
  final bool canAct;

  OpenedInvitationFile withFile(InvitationFile next) =>
      OpenedInvitationFile(file: next, canAct: canAct);

  @override
  List<Object?> get props => [file, canAct];
}

/// The decision on a file as it is sent
/// (`AdminReportInvitationFileResolveRequest`).
final class InvitationFileResolution extends Equatable {
  const InvitationFileResolution({
    required this.groupId,
    required this.decision,
    required this.templateId,
    this.ruleCode,
    this.reason,
    this.cooldownDays,
  });

  final String groupId;
  final InvitationFileDecision decision;

  /// "P1" to "P19" or "R1" to "R17"; for a warning and a cooldown.
  final String? ruleCode;
  final String? reason;

  /// 7 to 30; for a cooldown that is not the automatic one confirmed.
  final int? cooldownDays;
  final String templateId;

  @override
  List<Object?> get props => [
    groupId,
    decision,
    ruleCode,
    reason,
    cooldownDays,
    templateId,
  ];
}
