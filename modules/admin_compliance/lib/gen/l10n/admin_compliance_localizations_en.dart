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
  String incidentScreenTitle(String number) {
    return 'Incident $number';
  }

  @override
  String get incidentFactStatus => 'Status';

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
}
