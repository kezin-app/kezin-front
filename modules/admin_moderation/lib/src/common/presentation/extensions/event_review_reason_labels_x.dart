import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';

extension EventReviewReasonLabelX on EventReviewReason {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    EventReviewReason.pilot => l10n.caseEventReasonPilot,
    EventReviewReason.twoPerson => l10n.caseEventReasonTwoPerson,
    EventReviewReason.genderRestricted => l10n.caseEventReasonGenderRestricted,
    EventReviewReason.stopWordAmbiguous =>
      l10n.caseEventReasonStopWordAmbiguous,
    EventReviewReason.stopWordAutoHidden =>
      l10n.caseEventReasonStopWordAutoHidden,
    EventReviewReason.postReviewFlagged =>
      l10n.caseEventReasonPostReviewFlagged,
    EventReviewReason.stopWordMatch => l10n.caseEventReasonStopWordMatch,
  };
}
