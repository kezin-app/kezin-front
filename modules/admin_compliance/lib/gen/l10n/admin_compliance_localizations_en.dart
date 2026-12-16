// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_compliance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminComplianceLocalizationsEn extends AdminComplianceLocalizations {
  AdminComplianceLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get complianceRetry => 'Try again';

  @override
  String get complianceRefresh => 'Refresh';

  @override
  String get complianceClose => 'Close';

  @override
  String get complianceLoading => 'Loading';

  @override
  String get complianceNone => '—';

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
      'The whole code, for example reports.case.replied.';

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
  String get legalNotFoundTitle => 'Version not found';

  @override
  String get legalNotFoundDescription =>
      'The address names no version of a legal document.';

  @override
  String get legalNotFoundBack => 'Back to documents';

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

  @override
  String get complianceEntryAppConfig => 'App versions';

  @override
  String get complianceEntryAppConfigDescription =>
      'The latest and minimum app version per platform.';

  @override
  String get appConfigUpdated => 'Updated';

  @override
  String get appConfigUrlError =>
      'Enter a web address that starts with https:// or http://.';

  @override
  String get appConfigErrorVersionOrder =>
      'The minimum version cannot be above the latest version.';

  @override
  String get appConfigErrorKeyUnknown => 'This parameter does not exist.';

  @override
  String get appConfigErrorValueType =>
      'The value does not fit the type of this parameter.';

  @override
  String get appConfigErrorValidation =>
      'Some fields are not valid. Correct them and try again.';

  @override
  String get appPlatformIos => 'iOS';

  @override
  String get appPlatformAndroid => 'Android';

  @override
  String get appPlatformWeb => 'Web';

  @override
  String get appVersionsTitle => 'App versions';

  @override
  String get appVersionsMandatoryTitle =>
      'Raising the minimum makes the update mandatory';

  @override
  String get appVersionsMandatoryMessage =>
      'Installs older than the minimum version must update before they do anything else. An update to the latest version stays optional.';

  @override
  String get appVersionEdit => 'Change';

  @override
  String appVersionEditSemantics(String platform) {
    return 'Change the versions of $platform';
  }

  @override
  String get appVersionLatest => 'Latest version';

  @override
  String get appVersionMinimum => 'Minimum version';

  @override
  String get appVersionStoreUrl => 'Store address';

  @override
  String appVersionDialogTitle(String platform) {
    return 'Versions of $platform';
  }

  @override
  String get appVersionDialogDescription =>
      'Raising the minimum version makes the update mandatory for older installs.';

  @override
  String get appVersionSave => 'Save versions';

  @override
  String get appVersionFormatHelper => 'Three numbers, for example 1.4.0.';

  @override
  String get appVersionMinimumHelper =>
      'Three numbers, for example 1.2.0. Not above the latest version.';

  @override
  String get appVersionFormatError =>
      'Enter the version as three numbers, for example 1.4.0.';

  @override
  String get complianceEntryServerConfig => 'Parameters and working days';

  @override
  String get complianceEntryServerConfigDescription =>
      'Tunable server parameters and the working-day calendar behind the deadlines.';

  @override
  String get serverConfigTitle => 'Parameters and working days';

  @override
  String get serverConfigTabParameters => 'Parameters';

  @override
  String get serverConfigTabCalendar => 'Working days';

  @override
  String get parametersReviewTitle => 'Some events always stay in review';

  @override
  String get parametersReviewMessage =>
      'Whatever the pilot review is set to, two-person events, gender-restricted events and events with an ambiguous match stay in review.';

  @override
  String get parametersTitle => 'Server parameters';

  @override
  String get parametersDescription =>
      'Change a value to tune the server. Every change is logged with its reason.';

  @override
  String get parametersDescriptionReadOnly =>
      'Your role reads the parameters and cannot change them.';

  @override
  String get parametersTableLabel => 'Server parameters';

  @override
  String get parametersEmptyTitle => 'No parameters';

  @override
  String get parametersEmptyDescription =>
      'Parameters appear here once a module adds them.';

  @override
  String get parametersColumnKey => 'Parameter';

  @override
  String get parametersColumnDescription => 'What it does';

  @override
  String get parametersColumnValue => 'Value';

  @override
  String get parameterOn => 'On';

  @override
  String get parameterOff => 'Off';

  @override
  String parameterEditSemantics(String key) {
    return 'Change $key';
  }

  @override
  String parameterDialogTitle(String key) {
    return 'Change $key';
  }

  @override
  String get parameterSave => 'Save value';

  @override
  String get parameterEnabled => 'Enabled';

  @override
  String get parameterValue => 'Value';

  @override
  String get parameterNumberError => 'Enter a whole number.';

  @override
  String get parameterReason => 'Reason';

  @override
  String get parameterReasonHelper =>
      '5 to 1000 characters. It is kept in the action log.';

  @override
  String get parameterReasonError => 'Write a reason of 5 to 1000 characters.';

  @override
  String get calendarAppliesTitle => 'A change applies from now on';

  @override
  String get calendarAppliesMessage =>
      'It applies to deadlines computed after the change. Deadlines already stored are not recomputed.';

  @override
  String get calendarTitle => 'Working-day calendar';

  @override
  String get calendarDescription =>
      'Days that differ from Monday to Friday: holidays and transferred working days.';

  @override
  String get calendarTableLabel => 'Working-day calendar';

  @override
  String get calendarEmptyTitle => 'No days marked';

  @override
  String get calendarEmptyDescription => 'Every day follows Monday to Friday.';

  @override
  String get calendarColumnDay => 'Day';

  @override
  String get calendarColumnState => 'Kind of day';

  @override
  String get calendarColumnNote => 'Note';

  @override
  String get calendarWorking => 'Working day';

  @override
  String get calendarNonWorking => 'Non-working day';

  @override
  String get calendarMarkDay => 'Mark a day';

  @override
  String calendarEditSemantics(String day) {
    return 'Change $day';
  }

  @override
  String get calendarDialogTitle => 'Mark a day';

  @override
  String get calendarSave => 'Save day';

  @override
  String get calendarDayError => 'Enter a date.';

  @override
  String get calendarNoteError => 'The note can have up to 200 characters.';

  @override
  String get complianceEntryIncidents => 'Security incidents';

  @override
  String get complianceEntryIncidentsDescription =>
      'Register an incident and follow the countdown to notify the authorized body.';

  @override
  String get incidentsTitle => 'Security incidents';

  @override
  String get incidentsDescription =>
      'Personal-data incidents with the deadline to notify the authorized body: one working day after discovery.';

  @override
  String get incidentsTableLabel => 'Security incidents';

  @override
  String get incidentsEmptyTitle => 'No incidents';

  @override
  String get incidentsEmptyDescription =>
      'No incident has been registered yet.';

  @override
  String get incidentsEmptyFilteredTitle => 'No incident with this status';

  @override
  String get incidentsEmptyFilteredDescription => 'Choose another status.';

  @override
  String get incidentsRegister => 'Register incident';

  @override
  String get incidentsFilterAll => 'All';

  @override
  String get incidentsColumnNumber => 'Number';

  @override
  String get incidentsColumnTitle => 'Title';

  @override
  String get incidentsColumnStatus => 'Status';

  @override
  String get incidentsColumnDiscovered => 'Discovered';

  @override
  String get incidentsColumnDeadline => 'Authority deadline';

  @override
  String get incidentsColumnActions => 'Actions';

  @override
  String get incidentsOpen => 'Open';

  @override
  String incidentsOpenSemantics(String number) {
    return 'Open incident $number';
  }

  @override
  String get incidentsOverdue => 'Overdue';

  @override
  String get incidentsImmutableTitle => 'Incident entries cannot be changed';

  @override
  String get incidentsImmutableMessage =>
      'Every change is a new entry in the step log. An incident can be neither edited nor deleted.';

  @override
  String get incidentStatusOpen => 'Open';

  @override
  String get incidentStatusContained => 'Contained';

  @override
  String get incidentStatusAuthorityNotified => 'Authority notified';

  @override
  String get incidentStatusUsersNotified => 'Users notified';

  @override
  String get incidentStatusRemediated => 'Remediated';

  @override
  String get incidentStatusClosed => 'Closed';

  @override
  String get incidentClassificationUndetermined => 'Not assessed yet';

  @override
  String get incidentClassificationPersonalDataBreach => 'Personal-data breach';

  @override
  String get incidentClassificationNotBreach => 'Not a personal-data breach';

  @override
  String incidentRegisteredMessage(String number, String deadline) {
    return 'Incident $number registered. Authority deadline: $deadline.';
  }

  @override
  String get incidentErrorFutureDiscovery =>
      'The discovery time cannot be in the future.';

  @override
  String get incidentErrorNotFound => 'This incident no longer exists.';

  @override
  String get incidentNotFoundTitle => 'Incident not found';

  @override
  String get incidentNotFoundDescription => 'The address names no incident.';

  @override
  String get incidentNotFoundBack => 'Back to incidents';

  @override
  String get incidentErrorValidation =>
      'Check the form: some values are missing or too long.';

  @override
  String get incidentErrorTitle => 'Could not register';

  @override
  String get incidentRegisterTitle => 'Register an incident';

  @override
  String get incidentRegisterDescription =>
      'Record what is known now. The time to notify the authorized body counts from the discovery time.';

  @override
  String get incidentRegisterSubmit => 'Register';

  @override
  String get incidentRegisterCancel => 'Cancel';

  @override
  String get incidentRegisterConfirm => 'Confirm';

  @override
  String get incidentFieldTitle => 'Title';

  @override
  String get incidentFieldTitleHelper => 'A short name, 3 to 200 characters.';

  @override
  String get incidentFieldDescription => 'Description';

  @override
  String get incidentFieldDescriptionHelper =>
      'What happened, 10 to 4000 characters.';

  @override
  String get incidentFieldDiscoveredDate => 'Discovery date';

  @override
  String get incidentFieldDiscoveredTime => 'Discovery time';

  @override
  String get incidentFieldResponsible => 'Responsible person';

  @override
  String get incidentFieldSystems => 'Systems';

  @override
  String get incidentFieldSystemsHelper =>
      'The affected systems, separated by commas.';

  @override
  String get incidentFieldCategories => 'Data categories';

  @override
  String get incidentFieldCategoriesHelper =>
      'For example e-mail, phone number. Separated by commas.';

  @override
  String get incidentFieldSubjects => 'Approximate number of people';

  @override
  String get incidentFieldSubjectsHelper =>
      'Leave empty when it is not known yet.';

  @override
  String get incidentFieldConsequences => 'Possible consequences';

  @override
  String get incidentFieldErrorTitle => 'Enter 3 to 200 characters.';

  @override
  String get incidentFieldErrorDescription => 'Enter 10 to 4000 characters.';

  @override
  String get incidentFieldErrorResponsible => 'Enter 2 to 200 characters.';

  @override
  String get incidentFieldErrorSystems =>
      'Enter at least one system, up to 100 characters each.';

  @override
  String get incidentFieldErrorCategories =>
      'Each category can have up to 100 characters.';

  @override
  String get incidentFieldErrorSubjects => 'Enter a whole number, 0 or more.';

  @override
  String get incidentFieldErrorConsequences => 'Enter up to 4000 characters.';

  @override
  String get incidentFieldErrorDiscovered =>
      'The discovery time cannot be in the future.';

  @override
  String get incidentFactClassification => 'Assessment';

  @override
  String get incidentFactDiscovered => 'Discovered';

  @override
  String get incidentFactRegistered => 'Registered';

  @override
  String get incidentFactRegisteredBy => 'Registered by';

  @override
  String get incidentFactResponsible => 'Responsible person';

  @override
  String get incidentFactSystems => 'Systems';

  @override
  String get incidentFactCategories => 'Data categories';

  @override
  String get incidentFactSubjects => 'Approximate number of people';

  @override
  String get incidentFactConsequences => 'Possible consequences';

  @override
  String get incidentFactDescription => 'Description';

  @override
  String get incidentFactAuthorityDeadline => 'Authority deadline';

  @override
  String get incidentFactAuthorityNotified => 'Authority notified';

  @override
  String get incidentFactUsersNotified => 'Users notified';

  @override
  String get incidentFactAlert => '75 % alert raised';

  @override
  String get incidentFactNotYet => 'Not yet';

  @override
  String get incidentDeadlineOverdueTitle =>
      'The authority deadline has passed';

  @override
  String incidentDeadlineOverdueMessage(String deadline) {
    return 'Tell the authorized body now and record the step. The deadline was $deadline.';
  }

  @override
  String get incidentDeadlineAlertTitle => 'Over 75 % of the time has passed';

  @override
  String incidentDeadlineAlertMessage(String deadline) {
    return 'The authorized body has not been notified yet. The deadline is $deadline.';
  }

  @override
  String get incidentLoading => 'Loading the incident';

  @override
  String get incidentStepKindContain => 'Contain the incident';

  @override
  String get incidentStepKindAssess => 'Assess the data affected';

  @override
  String get incidentStepKindNotifyAuthority => 'Notify the authorized body';

  @override
  String get incidentStepKindNotifyUsers => 'Notify affected users';

  @override
  String get incidentStepKindRemediate => 'Remediate';

  @override
  String get incidentStepKindDocument => 'Document';

  @override
  String get incidentStepKindNote => 'Note';

  @override
  String get incidentChecklistTitle => 'Checklist';

  @override
  String get incidentChecklistNotDone => 'Not done yet';

  @override
  String incidentChecklistDoneAt(String time) {
    return 'Done $time';
  }

  @override
  String get incidentStepRecord => 'Record step';

  @override
  String incidentStepRecordSemantics(String step) {
    return 'Record the step: $step';
  }

  @override
  String get incidentLogTitle => 'Step log';

  @override
  String get incidentLogDescription =>
      'Every entry is kept as recorded. Add a note to remark on or correct an earlier entry.';

  @override
  String get incidentLogDescriptionClosed => 'Every entry is kept as recorded.';

  @override
  String get incidentLogEmpty => 'No step has been recorded yet.';

  @override
  String get incidentLogAddNote => 'Add note';

  @override
  String incidentLogEntry(String step, String time, String who) {
    return '$step, $time, by $who';
  }

  @override
  String incidentLogEvidence(String reference) {
    return 'Evidence: $reference';
  }

  @override
  String incidentLogClassification(String value) {
    return 'Assessment: $value';
  }

  @override
  String incidentStepDialogTitle(String step) {
    return 'Record: $step';
  }

  @override
  String get incidentStepDialogDescription =>
      'The entry is added to the log with the time and evidence. It cannot be changed afterwards.';

  @override
  String get incidentNoteDialogTitle => 'Add a note';

  @override
  String get incidentNoteDialogDescription =>
      'A note remarks on or corrects an earlier entry. The earlier entry stays as it was.';

  @override
  String get incidentStepDoneDate => 'Date done';

  @override
  String get incidentStepDoneTime => 'Time done';

  @override
  String get incidentStepEvidence => 'Evidence reference';

  @override
  String get incidentStepEvidenceHelper =>
      'A link, a ticket or a file name, up to 500 characters.';

  @override
  String get incidentStepNote => 'Note';

  @override
  String get incidentStepClassification => 'Assessment';

  @override
  String get incidentStepErrorClassification => 'Choose the assessment.';

  @override
  String get incidentStepErrorNote => 'Enter a note, up to 4000 characters.';

  @override
  String get incidentStepErrorEvidence => 'Enter up to 500 characters.';

  @override
  String get incidentStepSubmit => 'Save entry';

  @override
  String get incidentStepCancel => 'Cancel';

  @override
  String get incidentStepConfirm => 'Confirm';

  @override
  String get incidentStepErrorTitle => 'Could not save';

  @override
  String get incidentErrorStepOrder =>
      'Earlier steps are not done yet, or this step is already recorded.';

  @override
  String get incidentErrorClassificationRequired =>
      'Choose whether personal data was affected.';

  @override
  String get incidentErrorClosed =>
      'This incident is closed and cannot be changed.';

  @override
  String get incidentErrorNoticeText =>
      'Enter the notice text in all three languages.';

  @override
  String get incidentAuthorityNoticeButton => 'Authority notice';

  @override
  String get incidentAuthorityNoticeTitle => 'Notice to the authorized body';

  @override
  String get incidentAuthorityNoticeDescription =>
      'Prefilled from the incident in Russian and Kazakh. Send it outside the admin panel, then record the step \"Notify the authorized body\".';

  @override
  String incidentAuthorityNoticeOperator(String name, String contact) {
    return 'Operator: $name, $contact';
  }

  @override
  String get incidentAuthorityNoticeRu => 'Russian';

  @override
  String get incidentAuthorityNoticeKk => 'Kazakh';

  @override
  String get incidentAuthorityNoticeCopy => 'Copy';

  @override
  String incidentAuthorityNoticeCopySemantics(String language) {
    return 'Copy the notice in $language';
  }

  @override
  String get incidentAuthorityNoticeCopied => 'Copied';

  @override
  String get incidentNotifyButton => 'Notify users';

  @override
  String get incidentNotifyTitle => 'Notify users';

  @override
  String get incidentNotifyDescription =>
      'The notice is sent in-app and by push, in the language of each recipient. Add an SMS when it is needed.';

  @override
  String get incidentNotifyAudienceLabel => 'Who gets the notice';

  @override
  String get incidentNotifyAudienceListed => 'Listed users';

  @override
  String get incidentNotifyAudienceAll => 'All active users';

  @override
  String get incidentNotifyUserIds => 'User IDs';

  @override
  String get incidentNotifyUserIdsHelper =>
      'One per line or separated by commas.';

  @override
  String get incidentNotifyUserIdsError =>
      'Enter at least one valid user ID (UUID).';

  @override
  String get incidentNotifySms => 'Also send by SMS';

  @override
  String get incidentNotifySmsHelper => 'In-app and push are always used.';

  @override
  String get incidentNotifyTextRu => 'Notice text, Russian';

  @override
  String get incidentNotifyTextKk => 'Notice text, Kazakh';

  @override
  String get incidentNotifyTextEn => 'Notice text, English';

  @override
  String get incidentNotifyTextError => 'Enter 1 to 1000 characters.';

  @override
  String get incidentNotifyReview => 'Review and send';

  @override
  String get incidentNotifyConfirmTitle => 'Send the notice?';

  @override
  String incidentNotifyConfirmMessage(String audience, String channels) {
    return 'The notice goes to $audience through $channels now. It cannot be recalled.';
  }

  @override
  String incidentNotifyConfirmAudienceListed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listed users',
      one: '1 listed user',
    );
    return '$_temp0';
  }

  @override
  String get incidentNotifyConfirmAudienceAll => 'all active users';

  @override
  String get incidentNotifyChannelsInAppPush => 'in-app and push';

  @override
  String get incidentNotifyChannelsWithSms => 'in-app, push and SMS';

  @override
  String get incidentNotifySend => 'Send';

  @override
  String get incidentNotifyBack => 'Back';

  @override
  String get incidentNoticesTitle => 'Notices sent to users';

  @override
  String get incidentNoticesEmpty => 'No notice has been sent to users yet.';

  @override
  String incidentNoticeLine(
    String time,
    String audience,
    int count,
    String channels,
    String who,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipients',
      one: '1 recipient',
    );
    return '$time: $audience, $_temp0, $channels, by $who';
  }

  @override
  String get incidentNoticeAudienceListed => 'listed users';

  @override
  String get incidentNoticeAudienceAll => 'all active users';

  @override
  String get incidentChannelInApp => 'in-app';

  @override
  String get incidentChannelPush => 'push';

  @override
  String get incidentChannelSms => 'SMS';

  @override
  String get incidentChecklistDone => 'Done';

  @override
  String get incidentCloseSection => 'Close the incident';

  @override
  String get incidentCloseSectionHint =>
      'Close it with the root cause and the fix. A closed incident cannot be reopened, edited or deleted.';

  @override
  String get incidentCloseButton => 'Close incident';

  @override
  String get incidentCloseTitle => 'Close the incident';

  @override
  String get incidentCloseDescription =>
      'Write the root cause and the fix. After closing, the incident cannot be reopened, edited or deleted.';

  @override
  String get incidentCloseNotBreachNote =>
      'The assessment found no personal data affected. The incident closes as not a personal-data breach, without notifying the authorized body.';

  @override
  String get incidentCloseRootCause => 'Root cause';

  @override
  String get incidentCloseFix => 'Fix';

  @override
  String get incidentCloseJustification =>
      'Why it is not a personal-data breach';

  @override
  String get incidentCloseTextHelper => '5 to 4000 characters.';

  @override
  String get incidentCloseTextError => 'Enter 5 to 4000 characters.';

  @override
  String get incidentCloseSubmit => 'Close incident';

  @override
  String get incidentCloseCancel => 'Cancel';

  @override
  String get incidentCloseErrorTitle => 'Could not close';

  @override
  String incidentErrorStepsIncomplete(String steps) {
    return 'The incident cannot be closed yet. Missing: $steps.';
  }

  @override
  String get incidentErrorStepsIncompleteGeneric =>
      'The incident cannot be closed yet: some steps are missing.';

  @override
  String get incidentClosedTitle => 'Incident closed';

  @override
  String incidentClosedMessage(String time, String who) {
    return 'Closed $time by $who. It cannot be reopened, edited or deleted.';
  }

  @override
  String get incidentClosedSection => 'Closing record';

  @override
  String get incidentFactRootCause => 'Root cause';

  @override
  String get incidentFactFix => 'Fix';

  @override
  String get incidentFactJustification =>
      'Why it is not a personal-data breach';

  @override
  String get incidentErrorDateTimeRequired => 'Enter the date and time.';

  @override
  String get logActionAppConfigsCalendarDayUpdated => 'Calendar day changed';

  @override
  String get logActionAppConfigsMaintenanceWindowUpdated =>
      'Maintenance window changed';

  @override
  String get logActionAppConfigsParameterUpdated => 'Server parameter changed';

  @override
  String get logActionAppConfigsVersionUpdated => 'App version rule changed';

  @override
  String get logActionAttendancesRecordAdded => 'Attendance record added';

  @override
  String get logActionAttendancesRecordRemoved => 'Attendance record removed';

  @override
  String get logActionAuthStaffSignedIn => 'Staff sign-in';

  @override
  String get logActionAuthStaffLocked => 'Staff account locked';

  @override
  String get logActionIncidentsIncidentCreate => 'Incident registered';

  @override
  String get logActionIncidentsIncidentRecordStep => 'Incident step recorded';

  @override
  String get logActionIncidentsIncidentNotifyUsers =>
      'Users notified of an incident';

  @override
  String get logActionIncidentsIncidentClose => 'Incident closed';

  @override
  String get logActionLegalDocumentsVersionCreated =>
      'Legal document version created';

  @override
  String get logActionLegalDocumentsVersionTextUpdated =>
      'Legal document text saved';

  @override
  String get logActionLegalDocumentsVersionAnnounced =>
      'Legal document version announced';

  @override
  String get logActionLegalDocumentsVersionPublished =>
      'Legal document version published';

  @override
  String get logActionMediaPlacePhotoReserved => 'Place photo upload started';

  @override
  String get logActionMediaPlacePhotoCompleted => 'Place photo uploaded';

  @override
  String get logActionNotificationsStaffAlertMarkRead =>
      'Staff alert marked as read';

  @override
  String get logActionNotificationsStaffPushTokenRegister =>
      'Browser push turned on';

  @override
  String get logActionNotificationsStaffPushTokenDelete =>
      'Browser push turned off';

  @override
  String get logActionPlacesPlaceCreate => 'Place added';

  @override
  String get logActionPlacesPlaceUpdate => 'Place changed';

  @override
  String get logActionPlacesPlaceArchive => 'Place archived';

  @override
  String get logActionPlacesPlaceRestore => 'Place restored';

  @override
  String get logActionReportsCaseRegister => 'Case registered';

  @override
  String get logActionReportsCaseTriage => 'Case triaged';

  @override
  String get logActionReportsCaseAssign => 'Case assigned';

  @override
  String get logActionReportsCaseReply => 'Reply sent on a case';

  @override
  String get logActionReportsCaseAppealDecision => 'Appeal decided';

  @override
  String get logActionReportsCaseRecordPoliceReport => 'Police report recorded';

  @override
  String get logActionReportsAgeCheckResolve => 'Age check resolved';

  @override
  String get logActionReportsInvitationFileResolve => 'Invitation file decided';

  @override
  String get logActionReportsStopWordCreate => 'Stop word added';

  @override
  String get logActionReportsStopWordUpdate => 'Stop word changed';

  @override
  String get logActionReportsStopWordArchive => 'Stop word archived';

  @override
  String get logActionReportsModerationActionApplied =>
      'Automatic moderation action';

  @override
  String get logActionReportsActionApproveEvent => 'Event approved';

  @override
  String get logActionReportsActionDeclineEvent => 'Event declined';

  @override
  String get logActionReportsActionHideContent => 'Content hidden';

  @override
  String get logActionReportsActionRemoveContent => 'Content removed';

  @override
  String get logActionReportsActionHideProfilePhoto => 'Profile photo hidden';

  @override
  String get logActionReportsActionUnpublishEvent => 'Event unpublished';

  @override
  String get logActionReportsActionCancelEvent => 'Event cancelled';

  @override
  String get logActionReportsActionWarn => 'Warning issued';

  @override
  String get logActionReportsActionRestrict => 'Account restricted';

  @override
  String get logActionReportsActionSuspend => 'Account suspended';

  @override
  String get logActionReportsActionBan => 'Account banned';

  @override
  String get logActionReportsActionRestore => 'Restored';

  @override
  String get logActionReportsActionLiftAutomatedDecision =>
      'Automated decision lifted';

  @override
  String get logActionUsersAgeReviewDecided => 'Age review decided';

  @override
  String get logActionUsersCommercialBadgeSet => 'Commercial badge changed';

  @override
  String get logActionUsersDataSubjectRequestCreated =>
      'Data request registered';

  @override
  String get logActionUsersDataSubjectRequestVerified =>
      'Data request verified';

  @override
  String get logActionUsersDataSubjectRequestExecuted =>
      'Data request executed';

  @override
  String get logActionUsersLegalHoldPlaced => 'Legal hold placed';

  @override
  String get logActionUsersLegalHoldReleased => 'Legal hold released';

  @override
  String get logActionUsersStaffAccountCreated => 'Staff account created';

  @override
  String get logActionUsersStaffAccountDisabled => 'Staff account disabled';

  @override
  String get logActionUsersStaffAccountEnabled => 'Staff account enabled';

  @override
  String get logActionUsersStaffAccountRoleChanged => 'Staff role changed';

  @override
  String get logActionUsersStaffAccountSessionsRevoked =>
      'Staff signed out everywhere';

  @override
  String get logActionUsersStaffAccountSetupLinkReissued =>
      'New setup link issued';

  @override
  String get logModuleAnalytics => 'Metrics';

  @override
  String get logModuleAppConfigs => 'App configuration';

  @override
  String get logModuleAttendances => 'Attendance';

  @override
  String get logModuleAudits => 'Logs';

  @override
  String get logModuleAuth => 'Sign-in';

  @override
  String get logModuleIncidents => 'Incidents';

  @override
  String get logModuleLegalDocuments => 'Legal documents';

  @override
  String get logModuleMedia => 'Files';

  @override
  String get logModuleNotifications => 'Notifications';

  @override
  String get logModulePlaces => 'Places';

  @override
  String get logModuleReports => 'Moderation';

  @override
  String get logModuleUsers => 'Users';

  @override
  String get logObjectAgeReview => 'Age review';

  @override
  String get logObjectAnalyticsKzUserCounts => 'User counts';

  @override
  String get logObjectAnalyticsMetrics => 'Metrics';

  @override
  String get logObjectAppParameter => 'Server parameter';

  @override
  String get logObjectAppVersion => 'App version';

  @override
  String get logObjectAttendanceRecord => 'Attendance record';

  @override
  String get logObjectAuditAccessLog => 'Access log';

  @override
  String get logObjectAuditEntry => 'Log entry';

  @override
  String get logObjectCalendarDay => 'Calendar day';

  @override
  String get logObjectEvent => 'Event';

  @override
  String get logObjectIncident => 'Incident';

  @override
  String get logObjectLegalDocumentVersion => 'Legal document version';

  @override
  String get logObjectMaintenanceWindow => 'Maintenance window';

  @override
  String get logObjectMedia => 'File';

  @override
  String get logObjectModerationAction => 'Moderation action';

  @override
  String get logObjectPlace => 'Place';

  @override
  String get logObjectReportCase => 'Case';

  @override
  String get logObjectReportCaseGroup => 'Case group';

  @override
  String get logObjectStaffAccount => 'Staff account';

  @override
  String get logObjectStaffAlert => 'Staff alert';

  @override
  String get logObjectStaffPushToken => 'Browser push';

  @override
  String get logObjectStaffSession => 'Staff session';

  @override
  String get logObjectStopWord => 'Stop word';

  @override
  String get logObjectUser => 'User';

  @override
  String get logOpenObject => 'Open object';

  @override
  String get logOpenCase => 'Open case';
}
