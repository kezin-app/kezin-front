// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_compliance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminComplianceLocalizationsEn extends AdminComplianceLocalizations {
  AdminComplianceLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get complianceBack => 'Back';

  @override
  String get complianceRetry => 'Try again';

  @override
  String get complianceRefresh => 'Refresh';

  @override
  String get complianceClose => 'Close';

  @override
  String get complianceLoading => 'Loading';

  @override
  String get complianceNone => 'None';

  @override
  String get complianceOfflineTitle => 'No connection';

  @override
  String get complianceOfflineDescription =>
      'Check your connection and try again.';

  @override
  String get complianceErrorTitle => 'Could not load';

  @override
  String get complianceErrorDescription =>
      'Something went wrong. Try again in a moment.';

  @override
  String get complianceErrorForbidden => 'Your role cannot use this screen.';

  @override
  String get complianceErrorValidation =>
      'The filters are not valid. Correct them and apply again.';

  @override
  String get complianceErrorEntryNotFound => 'This entry no longer exists.';

  @override
  String get complianceActorSystem => 'System';

  @override
  String get complianceActorEmergency => 'Emergency admin';

  @override
  String get complianceActorUnknown => 'Unknown actor';

  @override
  String get complianceRoleSuperAdmin => 'Super admin';

  @override
  String get complianceRoleAdmin => 'Admin';

  @override
  String get complianceRoleModerator => 'Moderator';

  @override
  String get complianceRoleSupport => 'Support';

  @override
  String get complianceFiltersTitle => 'Filters';

  @override
  String get complianceFiltersActive => 'Filters (on)';

  @override
  String get complianceFilterApply => 'Apply';

  @override
  String get complianceFilterReset => 'Reset';

  @override
  String get complianceFilterFrom => 'From';

  @override
  String get complianceFilterTo => 'To';

  @override
  String get complianceFilterSelect => 'Select';

  @override
  String get complianceFilterRangeError =>
      'The end date must not be before the start date.';

  @override
  String get complianceFilterIdError => 'Enter a valid identifier (UUID).';

  @override
  String get complianceFilterIdHelper => 'An identifier (UUID).';

  @override
  String compliancePagination(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get complianceHomeTitle => 'Logs, legal documents and configuration';

  @override
  String get complianceHomeDescription =>
      'Read the logs and keep the legal documents and the app configuration up to date. What your role cannot change is read-only.';

  @override
  String complianceHomeOpenSemantics(String title) {
    return 'Open $title';
  }

  @override
  String get complianceEntryActionLog => 'Action log';

  @override
  String get complianceEntryActionLogDescription =>
      'Every action of staff and of the system, newest first.';

  @override
  String get complianceEntryAccessLog => 'Access log';

  @override
  String get complianceEntryAccessLogDescription =>
      'Every view of a full profile or a case, export and deletion.';

  @override
  String get actionLogTitle => 'Action log';

  @override
  String get actionLogDescription =>
      'Newest first. Open a row to see its details.';

  @override
  String get actionLogImmutableTitle => 'Entries cannot be edited or deleted';

  @override
  String get actionLogImmutableMessage =>
      'Each entry is chained to the one before it, so the log can only grow.';

  @override
  String get actionLogTableLabel => 'Action log entries';

  @override
  String get actionLogEmptyTitle => 'No entries yet';

  @override
  String get actionLogEmptyDescription => 'Staff actions will appear here.';

  @override
  String get actionLogEmptyFilteredTitle => 'Nothing matches the filters';

  @override
  String get actionLogEmptyFilteredDescription =>
      'Change or reset the filters.';

  @override
  String get actionLogColumnTime => 'Time';

  @override
  String get actionLogColumnActor => 'Actor';

  @override
  String get actionLogColumnSession => 'Session';

  @override
  String get actionLogColumnAction => 'Action';

  @override
  String get actionLogColumnModule => 'Module';

  @override
  String get actionLogColumnObject => 'Object';

  @override
  String get actionLogColumnActions => 'Actions';

  @override
  String get actionLogOpen => 'Details';

  @override
  String actionLogOpenSemantics(String action) {
    return 'Details of $action';
  }

  @override
  String get actionLogFiltersSubtitle =>
      'Narrow the log by actor, object, case or time.';

  @override
  String get actionLogFilterActor => 'Actor';

  @override
  String get actionLogFilterAction => 'Action';

  @override
  String get actionLogFilterActionHelper =>
      'Part of the code, for example reports.case.';

  @override
  String get actionLogFilterModule => 'Module';

  @override
  String get actionLogFilterObjectType => 'Object type';

  @override
  String get actionLogFilterObjectId => 'Object';

  @override
  String get actionLogFilterCase => 'Case';

  @override
  String get actionLogFilterEmergency => 'Emergency admin only';

  @override
  String get actionLogFilterEmergencyDescription =>
      'Lists every action of the emergency admin account.';

  @override
  String get actionLogEntryTitle => 'Action entry';

  @override
  String get actionLogEntryDescription =>
      'The entry as the server recorded it. It cannot be changed.';

  @override
  String get actionLogFactObjectId => 'Object identifier';

  @override
  String get actionLogFactCase => 'Case';

  @override
  String get actionLogFactRule => 'Rule';

  @override
  String get actionLogFactReason => 'Reason';

  @override
  String get actionLogFactEvidence => 'Evidence';

  @override
  String get actionLogFactAuthorityOrder => 'Authority order';

  @override
  String get actionLogFactRequest => 'Request';

  @override
  String get actionLogDetailsTitle => 'Recorded details';

  @override
  String get actionLogChainHashTitle => 'Chain hash';

  @override
  String actionLogChainHashSemantics(String hash) {
    return 'Chain hash $hash';
  }

  @override
  String get accessLogTitle => 'Access log';

  @override
  String get accessLogDescription =>
      'Who looked at or took out personal data, when and why.';

  @override
  String get accessLogNoticeTitle => 'Entries are removed after 12 months';

  @override
  String get accessLogNoticeMessage =>
      'Reading this log is itself logged. Entries cannot be edited or deleted.';

  @override
  String get accessLogTableLabel => 'Access log entries';

  @override
  String get accessLogEmptyTitle => 'No entries yet';

  @override
  String get accessLogEmptyDescription =>
      'Views and exports of personal data will appear here.';

  @override
  String get accessLogEmptyFilteredTitle => 'Nothing matches the filters';

  @override
  String get accessLogColumnTime => 'Time';

  @override
  String get accessLogColumnActor => 'Actor';

  @override
  String get accessLogColumnKind => 'Access';

  @override
  String get accessLogColumnObject => 'Object';

  @override
  String get accessLogColumnReason => 'Reason';

  @override
  String get accessLogColumnRemoved => 'Removed on';

  @override
  String get accessLogFiltersSubtitle =>
      'Narrow the log by actor, kind, object or time.';

  @override
  String get accessLogFilterKind => 'Kind of access';

  @override
  String get accessKindProfileView => 'Full profile view';

  @override
  String get accessKindCaseView => 'Case view';

  @override
  String get accessKindEventView => 'Event view';

  @override
  String get accessKindBlocksView => 'Blocks view';

  @override
  String get accessKindInvitationFileView => 'Invitation file view';

  @override
  String get accessKindPhoneSearch => 'Phone search';

  @override
  String get accessKindDataExport => 'Data export';

  @override
  String get accessKindDeletion => 'Deletion';

  @override
  String get accessKindCsvExport => 'CSV export';

  @override
  String get accessKindAccessLogView => 'Access log view';

  @override
  String get accessKindUnknown => 'Other access';

  @override
  String get complianceHomeEmptyTitle => 'Nothing to open yet';

  @override
  String get complianceHomeEmptyDescription =>
      'The screens of this section that your role may use will appear here.';

  @override
  String get actionLogSessionEmergency => 'Emergency';

  @override
  String get complianceEntryLegal => 'Legal documents';

  @override
  String get complianceEntryLegalDescription =>
      'Versions of the terms, policies and consents in Kazakh, Russian and English.';

  @override
  String get legalTitle => 'Legal documents';

  @override
  String get legalDescription =>
      'Every version of every document. Open a version to write its texts, announce it or publish it.';

  @override
  String get legalDescriptionReadOnly =>
      'Every version of every document. Your role reads them and cannot change them.';

  @override
  String get legalTableLabel => 'Versions of legal documents';

  @override
  String get legalEmptyTitle => 'No versions yet';

  @override
  String get legalEmptyDescription => 'Create a draft to start a document.';

  @override
  String get legalEmptyFilteredTitle => 'Nothing matches the filters';

  @override
  String get legalNewVersion => 'New version';

  @override
  String get legalFilterType => 'Document';

  @override
  String get legalFilterStatus => 'State';

  @override
  String get legalColumnType => 'Document';

  @override
  String get legalColumnVersion => 'Version';

  @override
  String get legalColumnState => 'State';

  @override
  String get legalColumnEffective => 'Effective';

  @override
  String get legalColumnConsent => 'New consent';

  @override
  String get legalColumnLanguages => 'Texts';

  @override
  String get legalConsentAsked => 'Users are asked';

  @override
  String get legalConsentNotAsked => 'Not asked';

  @override
  String get legalTypeTermsOfService => 'Terms of service';

  @override
  String get legalTypePrivacyPolicy => 'Privacy policy';

  @override
  String get legalTypePersonalDataConsent =>
      'Consent to personal data processing';

  @override
  String get legalTypeConsentC2Location => 'Location consent';

  @override
  String get legalTypeConsentC5Marketing => 'Marketing consent';

  @override
  String get legalTypeCommunityRules => 'Community rules';

  @override
  String get legalTypeOrganizerTerms => 'Organizer terms';

  @override
  String get legalTypeModerationPolicy => 'Moderation policy';

  @override
  String get legalStatusDraft => 'Draft';

  @override
  String get legalStatusAnnounced => 'Announced';

  @override
  String get legalStatusEffective => 'Effective';

  @override
  String get legalStatusSuperseded => 'Superseded';

  @override
  String get legalLanguageKk => 'Kazakh (KK)';

  @override
  String get legalLanguageRu => 'Russian (RU)';

  @override
  String get legalLanguageEn => 'English (EN)';

  @override
  String get legalLanguageSwitch => 'Language of the text';

  @override
  String get legalErrorTitle => 'Could not save';

  @override
  String get legalErrorVersionExists =>
      'This version already exists for the document.';

  @override
  String get legalErrorVersionNotIncreasing =>
      'The version must be greater than every existing version of the document.';

  @override
  String get legalErrorTextsMissing =>
      'Write the Kazakh and Russian texts first.';

  @override
  String get legalErrorNoticeTooShort =>
      'The version must take effect at least 10 calendar days from now.';

  @override
  String get legalErrorAlreadyAnnounced =>
      'Another version of this document is already announced.';

  @override
  String get legalErrorNotDraft =>
      'Only a draft can be changed. The page shows the current state.';

  @override
  String get legalErrorNotFirstVersion =>
      'Only the first version of a document can be published at once. Announce this one instead.';

  @override
  String get legalErrorNotFound => 'This version no longer exists.';

  @override
  String get legalErrorValidation =>
      'Some fields are not valid. Correct them and try again.';

  @override
  String get legalCreateTitle => 'New version';

  @override
  String get legalCreateDescription => 'Creates a draft. Write its texts next.';

  @override
  String get legalCreateAction => 'Create draft';

  @override
  String get legalCancel => 'Cancel';

  @override
  String get legalCreateTypeError => 'Choose a document.';

  @override
  String get legalCreateVersionLabel => 'Version';

  @override
  String get legalCreateVersionHelper =>
      'Major and minor, for example 1.1. It must be greater than every existing version.';

  @override
  String get legalCreateVersionError =>
      'Enter the version as two numbers, for example 1.1.';

  @override
  String get legalReconsentLabel => 'Ask users for new consent';

  @override
  String get legalReconsentDescription =>
      'Choose it for a material change: users are asked at the next launch or sign-in.';

  @override
  String legalVersionHeading(String type, String version) {
    return '$type $version';
  }

  @override
  String get legalFactAnnounced => 'Announced';

  @override
  String get legalFactEffective => 'Takes effect';

  @override
  String get legalFactSuperseded => 'Superseded';

  @override
  String get legalAuthoritativeTitle => 'Kazakh and Russian are authoritative';

  @override
  String get legalAuthoritativeMessage =>
      'The English text is a courtesy translation.';

  @override
  String get legalTextsMissingTitle => 'Texts are missing';

  @override
  String get legalTextsMissingMessage =>
      'Write the Kazakh and Russian texts before you announce or publish this version.';

  @override
  String get legalTextTitle => 'Title';

  @override
  String get legalTextSummary => 'Short summary of the key terms';

  @override
  String get legalTextSummaryHelper =>
      'What users see before they open the full text.';

  @override
  String get legalTextBody => 'Full text';

  @override
  String get legalTextBodyHelper => 'Markdown.';

  @override
  String get legalTextRequired => 'This field is required.';

  @override
  String legalTextSave(String language) {
    return 'Save text ($language)';
  }

  @override
  String get legalTextSaved => 'Text saved.';

  @override
  String get legalTextMissing => 'There is no text in this language yet.';

  @override
  String legalAnnounceTitle(String type, String version) {
    return 'Announce $type $version';
  }

  @override
  String get legalAnnounceDescription =>
      'Users get a notice. The version takes effect on the day you choose, at least 10 calendar days from now.';

  @override
  String get legalAnnounceAction => 'Announce';

  @override
  String get legalAnnounceDateLabel => 'Effective date';

  @override
  String get legalAnnounceDateHelper => 'At least 10 calendar days from now.';

  @override
  String get legalAnnounceDateError =>
      'Choose a date at least 10 calendar days from now.';

  @override
  String legalPublishTitle(String type, String version) {
    return 'Publish $type $version now';
  }

  @override
  String get legalPublishDescription =>
      'This is the first version of the document, so it takes effect at once. This cannot be undone.';

  @override
  String get legalPublishAction => 'Publish now';
}
