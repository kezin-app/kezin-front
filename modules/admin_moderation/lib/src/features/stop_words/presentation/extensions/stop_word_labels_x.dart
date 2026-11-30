import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:shared/admin_navigation.dart';

extension StopWordLanguageLabelX on StopWordLanguage {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    StopWordLanguage.kk => l10n.stopWordLanguageKk,
    StopWordLanguage.ru => l10n.stopWordLanguageRu,
    StopWordLanguage.en => l10n.stopWordLanguageEn,
  };
}

extension StopWordSeverityLabelX on StopWordSeverity {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    StopWordSeverity.clear => l10n.stopWordSeverityClear,
    StopWordSeverity.ambiguous => l10n.stopWordSeverityAmbiguous,
  };

  /// What a match does (BRQ-04 S5 steps 2-3).
  String hint(AdminModerationLocalizations l10n) => switch (this) {
    StopWordSeverity.clear => l10n.stopWordSeverityClearHint,
    StopWordSeverity.ambiguous => l10n.stopWordSeverityAmbiguousHint,
  };

  KezinStatusTone get tone => switch (this) {
    StopWordSeverity.clear => KezinStatusTone.error,
    StopWordSeverity.ambiguous => KezinStatusTone.warning,
  };
}

/// What the server's stable error codes of the stop-word operations say to
/// staff (never the message text of the server).
extension StopWordFailureTextX on Failure {
  String? get stopWordErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// Whether the term was removed meanwhile
  /// (`ADMIN_REPORT_STOP_WORD_ARCHIVED`) or is gone
  /// (`ADMIN_REPORT_STOP_WORD_NOT_FOUND`): the list reloads.
  bool get isStopWordStale =>
      stopWordErrorCode == 'ADMIN_REPORT_STOP_WORD_ARCHIVED' ||
      stopWordErrorCode == 'ADMIN_REPORT_STOP_WORD_NOT_FOUND';

  bool get isStopWordDuplicate =>
      stopWordErrorCode == 'ADMIN_REPORT_STOP_WORD_DUPLICATE';

  String stopWordMessage(AdminModerationLocalizations l10n) {
    if (isForbidden) return l10n.stopWordErrorForbidden;
    if (this is NoConnectionFailure) return l10n.caseOfflineTitle;
    return switch (stopWordErrorCode) {
      'ADMIN_REPORT_STOP_WORD_DUPLICATE' => l10n.stopWordErrorDuplicate,
      'ADMIN_REPORT_STOP_WORD_NOT_FOUND' => l10n.stopWordErrorNotFound,
      'ADMIN_REPORT_STOP_WORD_ARCHIVED' => l10n.stopWordErrorArchived,
      _ => l10n.stopWordError,
    };
  }
}
