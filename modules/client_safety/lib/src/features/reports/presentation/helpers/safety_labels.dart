import 'package:client_safety/gen/l10n/client_safety_localizations.dart';

/// The localized names of case states and outcomes (BRQ-11 S2). A key the
/// client does not know reads generically.
extension SafetyLabels on ClientSafetyLocalizations {
  String caseStatusLabel(String status) => switch (status) {
    'received' => caseStatusReceived,
    'in_review' => caseStatusInReview,
    'answered' => caseStatusAnswered,
    'appealed' => caseStatusAppealed,
    'closed' => caseStatusClosed,
    _ => caseStatusOther,
  };

  /// A reporter sees only the outcome about another user's sanction (A8).
  String? caseOutcomeLabel(String? outcome) => switch (outcome) {
    'action_taken' => caseOutcomeActionTaken,
    'no_violation_found' => caseOutcomeNoViolation,
    _ => null,
  };

  String? appealOutcomeLabel(String? outcome) => switch (outcome) {
    'upheld' => appealOutcomeUpheld,
    'rejected' => appealOutcomeRejected,
    'resolved' => appealOutcomeResolved,
    _ => null,
  };
}
