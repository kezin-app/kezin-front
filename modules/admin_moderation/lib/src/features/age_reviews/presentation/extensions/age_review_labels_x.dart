import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

extension AgeReviewStatusLabelX on AgeReviewStatus {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    AgeReviewStatus.open => l10n.ageReviewStatusOpen,
    AgeReviewStatus.refused => l10n.ageReviewStatusRefused,
    AgeReviewStatus.allowed => l10n.ageReviewStatusAllowed,
  };
}

extension AgeReviewDecisionLabelX on AgeReviewDecision {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    AgeReviewDecision.refused => l10n.ageReviewKeepRefusal,
    AgeReviewDecision.allowed => l10n.ageReviewAllowRegistration,
  };

  String title(AdminModerationLocalizations l10n) => switch (this) {
    AgeReviewDecision.refused => l10n.ageReviewKeepTitle,
    AgeReviewDecision.allowed => l10n.ageReviewAllowTitle,
  };

  String description(AdminModerationLocalizations l10n) => switch (this) {
    AgeReviewDecision.refused => l10n.ageReviewKeepDescription,
    AgeReviewDecision.allowed => l10n.ageReviewAllowDescription,
  };

  String semantics(AdminModerationLocalizations l10n, String date) =>
      switch (this) {
        AgeReviewDecision.refused => l10n.ageReviewKeepSemantics(date),
        AgeReviewDecision.allowed => l10n.ageReviewAllowSemantics(date),
      };

  String decidedMessage(AdminModerationLocalizations l10n) => switch (this) {
    AgeReviewDecision.refused => l10n.ageReviewDecidedKept,
    AgeReviewDecision.allowed => l10n.ageReviewDecidedAllowed,
  };
}

/// What the server's stable error codes of the age review operations say to
/// staff (never the message text of the server).
extension AgeReviewFailureTextX on Failure {
  String? get ageReviewErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// Whether the review was decided meanwhile
  /// (`ADMIN_AGE_REVIEW_ALREADY_DECIDED`) or is gone
  /// (`ADMIN_AGE_REVIEW_NOT_FOUND`): the list reloads.
  bool get isAgeReviewStale =>
      ageReviewErrorCode == 'ADMIN_AGE_REVIEW_ALREADY_DECIDED' ||
      ageReviewErrorCode == 'ADMIN_AGE_REVIEW_NOT_FOUND';

  String ageReviewMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.ageReviewErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (ageReviewErrorCode) {
      'ADMIN_AGE_REVIEW_ALREADY_DECIDED' => l10n.ageReviewErrorAlreadyDecided,
      'ADMIN_AGE_REVIEW_NOT_FOUND' => l10n.ageReviewErrorNotFound,
      _ => l10n.ageReviewError,
    };
  }
}
