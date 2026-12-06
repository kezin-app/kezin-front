import 'package:shared/src/common/navigation/client_route_contract.dart';

/// What an appeal is filed against (`ReportAppealSubjectType`, BRQ-11 S2
/// step 3, S4).
enum AppealSubject {
  /// The reasoned reply to the user's own report (within 14 days).
  caseReply,

  /// A moderation action against the user (warning, restriction, ban ...).
  moderationDecision,

  /// An automated measure (Approval-only joining, invitation cooldown,
  /// event auto-hide).
  automatedDecision,
}

/// Opens the appeal of a decision (BRQ-01 A19, BRQ-11 S2, S4).
///
/// The restricted-account state, the event page, the event editor and My
/// requests ask for it; Story 111.3 registers the opener (the appeal form).
class AppealRouteContract extends ClientRouteContract {
  const AppealRouteContract({
    required this.appealCaseId,
    this.subject = AppealSubject.moderationDecision,
  });

  /// The id of what is appealed: the case (reply), the moderation action or
  /// the automated decision, as [subject] says.
  final String appealCaseId;

  final AppealSubject subject;

  @override
  List<Object?> get props => [appealCaseId, subject];
}
