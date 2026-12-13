import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';

extension ReviewedEventStateLabelX on ReviewedEventState {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    ReviewedEventState.draft => l10n.caseEventStateDraft,
    ReviewedEventState.underReview => l10n.caseEventStateUnderReview,
    ReviewedEventState.published => l10n.caseEventStatePublished,
    ReviewedEventState.hidden => l10n.caseEventStateHidden,
    ReviewedEventState.cancelled => l10n.caseEventStateCancelled,
    ReviewedEventState.completed => l10n.caseEventStateCompleted,
  };
}
