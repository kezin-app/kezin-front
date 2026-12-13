import 'package:admin_compliance/gen/l10n/admin_compliance_localizations.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';

extension LegalDocumentTypeLabelX on LegalDocumentType {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    LegalDocumentType.termsOfService => l10n.legalTypeTermsOfService,
    LegalDocumentType.privacyPolicy => l10n.legalTypePrivacyPolicy,
    LegalDocumentType.personalDataConsent => l10n.legalTypePersonalDataConsent,
    LegalDocumentType.consentC2Location => l10n.legalTypeConsentC2Location,
    LegalDocumentType.consentC5Marketing => l10n.legalTypeConsentC5Marketing,
    LegalDocumentType.communityRules => l10n.legalTypeCommunityRules,
    LegalDocumentType.organizerTerms => l10n.legalTypeOrganizerTerms,
    LegalDocumentType.moderationPolicy => l10n.legalTypeModerationPolicy,
  };
}

extension LegalDocumentStatusLabelX on LegalDocumentStatus {
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    LegalDocumentStatus.draft => l10n.legalStatusDraft,
    LegalDocumentStatus.announced => l10n.legalStatusAnnounced,
    LegalDocumentStatus.effective => l10n.legalStatusEffective,
    LegalDocumentStatus.superseded => l10n.legalStatusSuperseded,
  };

  KezinStatusTone get tone => switch (this) {
    LegalDocumentStatus.draft => KezinStatusTone.neutral,
    LegalDocumentStatus.announced => KezinStatusTone.warning,
    LegalDocumentStatus.effective => KezinStatusTone.success,
    LegalDocumentStatus.superseded => KezinStatusTone.neutral,
  };
}

extension LegalLanguageLabelX on LegalLanguage {
  /// "Kazakh (KK)".
  String label(AdminComplianceLocalizations l10n) => switch (this) {
    LegalLanguage.kk => l10n.legalLanguageKk,
    LegalLanguage.ru => l10n.legalLanguageRu,
    LegalLanguage.en => l10n.legalLanguageEn,
  };

  /// "KK".
  String get code => value.toUpperCase();
}

/// What the server's stable error codes of the legal document operations
/// say to staff (BRQ-14 4.7).
extension LegalFailureTextX on Failure {
  String legalMessage(AdminComplianceLocalizations l10n) {
    if (details?.statusCode == 403) return l10n.complianceErrorForbidden;
    if (this is NoConnectionFailure) return l10n.complianceOfflineTitle;
    return switch (complianceErrorCode) {
      'LEGAL_DOCUMENT_VERSION_EXISTS' => l10n.legalErrorVersionExists,
      'LEGAL_DOCUMENT_VERSION_NOT_INCREASING' =>
        l10n.legalErrorVersionNotIncreasing,
      'LEGAL_DOCUMENT_TEXTS_MISSING' => l10n.legalErrorTextsMissing,
      'LEGAL_DOCUMENT_NOTICE_TOO_SHORT' => l10n.legalErrorNoticeTooShort,
      'LEGAL_DOCUMENT_ALREADY_ANNOUNCED' => l10n.legalErrorAlreadyAnnounced,
      'LEGAL_DOCUMENT_NOT_DRAFT' => l10n.legalErrorNotDraft,
      'LEGAL_DOCUMENT_NOT_FIRST_VERSION' => l10n.legalErrorNotFirstVersion,
      'LEGAL_DOCUMENT_NOT_FOUND' => l10n.legalErrorNotFound,
      'VALIDATION_ERROR' => l10n.legalErrorValidation,
      _ => l10n.complianceErrorDescription,
    };
  }

  /// The address names no version: an unknown id, or a malformed one, which
  /// the server refuses as invalid. There is nothing to retry.
  bool get isLegalVersionMissing => const {
    'LEGAL_DOCUMENT_NOT_FOUND',
    'VALIDATION_FAILED',
  }.contains(complianceErrorCode);

  /// The version changed or is gone while the form was open, so the page
  /// shows what the server has now.
  bool get isLegalStale => const {
    'LEGAL_DOCUMENT_NOT_DRAFT',
    'LEGAL_DOCUMENT_NOT_FOUND',
  }.contains(complianceErrorCode);
}
