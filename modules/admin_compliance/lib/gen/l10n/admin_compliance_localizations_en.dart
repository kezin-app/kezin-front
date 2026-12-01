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
}
