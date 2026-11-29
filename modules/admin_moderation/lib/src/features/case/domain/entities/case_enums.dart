/// Where a case came from (`AdminReportCaseResponse.source`).
enum CaseSource { app, webForm, staffRegistered, system }

/// How a decided case ended (`AdminReportOutcome`).
enum CaseOutcome { actionTaken, noViolationFound }

/// What a case group is made of (`AdminReportGroupSummary.kind`).
enum CaseGroupKind { target, invitationSender }

/// The state of a case group (`AdminReportGroupSummary.status`).
enum CaseGroupStatus { open, decided, replied, closed }

/// What a moderation action did (`AdminReportActionType`).
enum CaseActionType {
  approveEvent,
  declineEvent,
  hideContent,
  removeContent,
  hideProfilePhoto,
  unpublishEvent,
  cancelEvent,
  warn,
  restrict,
  suspend,
  ban,
  restore,
  liftAutomatedDecision,
}

/// Where a moderation action stands (`AdminReportActionStatus`).
enum CaseActionStatus { scheduled, active, ended, reverted }

/// The kind of a restriction (`AdminReportRestrictionKind`).
enum CaseRestrictionKind {
  noPublicEventCreation,
  approvalOnlyJoining,
  invitationCooldown,
}

/// How the 7-day age check of a suspected minor ended
/// (`AdminReportAction.age_check_outcome`): a moderator's decision, or
/// `expired` when the server found no decision after 7 days (BRQ-13 A7).
enum AgeCheckOutcome { confirmedMinor, refuted, expired }
