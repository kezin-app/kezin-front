// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_compliance_localizations_en.dart';
import 'admin_compliance_localizations_kk.dart';
import 'admin_compliance_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminComplianceLocalizations
/// returned by `AdminComplianceLocalizations.of(context)`.
///
/// Applications need to include `AdminComplianceLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_compliance_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminComplianceLocalizations.localizationsDelegates,
///   supportedLocales: AdminComplianceLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AdminComplianceLocalizations.supportedLocales
/// property.
abstract class AdminComplianceLocalizations {
  AdminComplianceLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminComplianceLocalizations of(BuildContext context) {
    return Localizations.of<AdminComplianceLocalizations>(
      context,
      AdminComplianceLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminComplianceLocalizations> delegate =
      _AdminComplianceLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @complianceBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get complianceBack;

  /// No description provided for @complianceRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get complianceRetry;

  /// No description provided for @complianceRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get complianceRefresh;

  /// No description provided for @complianceClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get complianceClose;

  /// No description provided for @complianceLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get complianceLoading;

  /// No description provided for @complianceNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get complianceNone;

  /// No description provided for @complianceOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get complianceOfflineTitle;

  /// No description provided for @complianceOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get complianceOfflineDescription;

  /// No description provided for @complianceErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get complianceErrorTitle;

  /// No description provided for @complianceErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again in a moment.'**
  String get complianceErrorDescription;

  /// No description provided for @complianceErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot use this screen.'**
  String get complianceErrorForbidden;

  /// No description provided for @complianceErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'The filters are not valid. Correct them and apply again.'**
  String get complianceErrorValidation;

  /// No description provided for @complianceErrorEntryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This entry no longer exists.'**
  String get complianceErrorEntryNotFound;

  /// No description provided for @complianceActorSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get complianceActorSystem;

  /// No description provided for @complianceActorEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency admin'**
  String get complianceActorEmergency;

  /// No description provided for @complianceActorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown actor'**
  String get complianceActorUnknown;

  /// No description provided for @complianceRoleSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get complianceRoleSuperAdmin;

  /// No description provided for @complianceRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get complianceRoleAdmin;

  /// No description provided for @complianceRoleModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get complianceRoleModerator;

  /// No description provided for @complianceRoleSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get complianceRoleSupport;

  /// No description provided for @complianceFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get complianceFiltersTitle;

  /// No description provided for @complianceFiltersActive.
  ///
  /// In en, this message translates to:
  /// **'Filters (on)'**
  String get complianceFiltersActive;

  /// No description provided for @complianceFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get complianceFilterApply;

  /// No description provided for @complianceFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get complianceFilterReset;

  /// No description provided for @complianceFilterFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get complianceFilterFrom;

  /// No description provided for @complianceFilterTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get complianceFilterTo;

  /// No description provided for @complianceFilterSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get complianceFilterSelect;

  /// No description provided for @complianceFilterRangeError.
  ///
  /// In en, this message translates to:
  /// **'The end date must not be before the start date.'**
  String get complianceFilterRangeError;

  /// No description provided for @complianceFilterIdError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid identifier (UUID).'**
  String get complianceFilterIdError;

  /// No description provided for @complianceFilterIdHelper.
  ///
  /// In en, this message translates to:
  /// **'An identifier (UUID).'**
  String get complianceFilterIdHelper;

  /// No description provided for @compliancePagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String compliancePagination(int page, int total);

  /// No description provided for @complianceHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Logs, legal documents and configuration'**
  String get complianceHomeTitle;

  /// No description provided for @complianceHomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Read the logs and keep the legal documents and the app configuration up to date. What your role cannot change is read-only.'**
  String get complianceHomeDescription;

  /// No description provided for @complianceHomeOpenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String complianceHomeOpenSemantics(String title);

  /// No description provided for @complianceEntryActionLog.
  ///
  /// In en, this message translates to:
  /// **'Action log'**
  String get complianceEntryActionLog;

  /// No description provided for @complianceEntryActionLogDescription.
  ///
  /// In en, this message translates to:
  /// **'Every action of staff and of the system, newest first.'**
  String get complianceEntryActionLogDescription;

  /// No description provided for @complianceEntryAccessLog.
  ///
  /// In en, this message translates to:
  /// **'Access log'**
  String get complianceEntryAccessLog;

  /// No description provided for @complianceEntryAccessLogDescription.
  ///
  /// In en, this message translates to:
  /// **'Every view of a full profile or a case, export and deletion.'**
  String get complianceEntryAccessLogDescription;

  /// No description provided for @actionLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Action log'**
  String get actionLogTitle;

  /// No description provided for @actionLogDescription.
  ///
  /// In en, this message translates to:
  /// **'Newest first. Open a row to see its details.'**
  String get actionLogDescription;

  /// No description provided for @actionLogImmutableTitle.
  ///
  /// In en, this message translates to:
  /// **'Entries cannot be edited or deleted'**
  String get actionLogImmutableTitle;

  /// No description provided for @actionLogImmutableMessage.
  ///
  /// In en, this message translates to:
  /// **'Each entry is chained to the one before it, so the log can only grow.'**
  String get actionLogImmutableMessage;

  /// No description provided for @actionLogTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Action log entries'**
  String get actionLogTableLabel;

  /// No description provided for @actionLogEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get actionLogEmptyTitle;

  /// No description provided for @actionLogEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Staff actions will appear here.'**
  String get actionLogEmptyDescription;

  /// No description provided for @actionLogEmptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches the filters'**
  String get actionLogEmptyFilteredTitle;

  /// No description provided for @actionLogEmptyFilteredDescription.
  ///
  /// In en, this message translates to:
  /// **'Change or reset the filters.'**
  String get actionLogEmptyFilteredDescription;

  /// No description provided for @actionLogColumnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get actionLogColumnTime;

  /// No description provided for @actionLogColumnActor.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get actionLogColumnActor;

  /// No description provided for @actionLogColumnSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get actionLogColumnSession;

  /// No description provided for @actionLogColumnAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get actionLogColumnAction;

  /// No description provided for @actionLogColumnModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get actionLogColumnModule;

  /// No description provided for @actionLogColumnObject.
  ///
  /// In en, this message translates to:
  /// **'Object'**
  String get actionLogColumnObject;

  /// No description provided for @actionLogColumnActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actionLogColumnActions;

  /// No description provided for @actionLogOpen.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get actionLogOpen;

  /// No description provided for @actionLogOpenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Details of {action}'**
  String actionLogOpenSemantics(String action);

  /// No description provided for @actionLogFiltersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow the log by actor, object, case or time.'**
  String get actionLogFiltersSubtitle;

  /// No description provided for @actionLogFilterActor.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get actionLogFilterActor;

  /// No description provided for @actionLogFilterAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get actionLogFilterAction;

  /// No description provided for @actionLogFilterActionHelper.
  ///
  /// In en, this message translates to:
  /// **'Part of the code, for example reports.case.'**
  String get actionLogFilterActionHelper;

  /// No description provided for @actionLogFilterModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get actionLogFilterModule;

  /// No description provided for @actionLogFilterObjectType.
  ///
  /// In en, this message translates to:
  /// **'Object type'**
  String get actionLogFilterObjectType;

  /// No description provided for @actionLogFilterObjectId.
  ///
  /// In en, this message translates to:
  /// **'Object'**
  String get actionLogFilterObjectId;

  /// No description provided for @actionLogFilterCase.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get actionLogFilterCase;

  /// No description provided for @actionLogFilterEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency admin only'**
  String get actionLogFilterEmergency;

  /// No description provided for @actionLogFilterEmergencyDescription.
  ///
  /// In en, this message translates to:
  /// **'Lists every action of the emergency admin account.'**
  String get actionLogFilterEmergencyDescription;

  /// No description provided for @actionLogEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Action entry'**
  String get actionLogEntryTitle;

  /// No description provided for @actionLogEntryDescription.
  ///
  /// In en, this message translates to:
  /// **'The entry as the server recorded it. It cannot be changed.'**
  String get actionLogEntryDescription;

  /// No description provided for @actionLogFactObjectId.
  ///
  /// In en, this message translates to:
  /// **'Object identifier'**
  String get actionLogFactObjectId;

  /// No description provided for @actionLogFactCase.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get actionLogFactCase;

  /// No description provided for @actionLogFactRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get actionLogFactRule;

  /// No description provided for @actionLogFactReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get actionLogFactReason;

  /// No description provided for @actionLogFactEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get actionLogFactEvidence;

  /// No description provided for @actionLogFactAuthorityOrder.
  ///
  /// In en, this message translates to:
  /// **'Authority order'**
  String get actionLogFactAuthorityOrder;

  /// No description provided for @actionLogFactRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get actionLogFactRequest;

  /// No description provided for @actionLogDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recorded details'**
  String get actionLogDetailsTitle;

  /// No description provided for @actionLogChainHashTitle.
  ///
  /// In en, this message translates to:
  /// **'Chain hash'**
  String get actionLogChainHashTitle;

  /// No description provided for @actionLogChainHashSemantics.
  ///
  /// In en, this message translates to:
  /// **'Chain hash {hash}'**
  String actionLogChainHashSemantics(String hash);

  /// No description provided for @accessLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Access log'**
  String get accessLogTitle;

  /// No description provided for @accessLogDescription.
  ///
  /// In en, this message translates to:
  /// **'Who looked at or took out personal data, when and why.'**
  String get accessLogDescription;

  /// No description provided for @accessLogNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Entries are removed after 12 months'**
  String get accessLogNoticeTitle;

  /// No description provided for @accessLogNoticeMessage.
  ///
  /// In en, this message translates to:
  /// **'Reading this log is itself logged. Entries cannot be edited or deleted.'**
  String get accessLogNoticeMessage;

  /// No description provided for @accessLogTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Access log entries'**
  String get accessLogTableLabel;

  /// No description provided for @accessLogEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get accessLogEmptyTitle;

  /// No description provided for @accessLogEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Views and exports of personal data will appear here.'**
  String get accessLogEmptyDescription;

  /// No description provided for @accessLogEmptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches the filters'**
  String get accessLogEmptyFilteredTitle;

  /// No description provided for @accessLogColumnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get accessLogColumnTime;

  /// No description provided for @accessLogColumnActor.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get accessLogColumnActor;

  /// No description provided for @accessLogColumnKind.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get accessLogColumnKind;

  /// No description provided for @accessLogColumnObject.
  ///
  /// In en, this message translates to:
  /// **'Object'**
  String get accessLogColumnObject;

  /// No description provided for @accessLogColumnReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get accessLogColumnReason;

  /// No description provided for @accessLogColumnRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed on'**
  String get accessLogColumnRemoved;

  /// No description provided for @accessLogFiltersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow the log by actor, kind, object or time.'**
  String get accessLogFiltersSubtitle;

  /// No description provided for @accessLogFilterKind.
  ///
  /// In en, this message translates to:
  /// **'Kind of access'**
  String get accessLogFilterKind;

  /// No description provided for @accessKindProfileView.
  ///
  /// In en, this message translates to:
  /// **'Full profile view'**
  String get accessKindProfileView;

  /// No description provided for @accessKindCaseView.
  ///
  /// In en, this message translates to:
  /// **'Case view'**
  String get accessKindCaseView;

  /// No description provided for @accessKindEventView.
  ///
  /// In en, this message translates to:
  /// **'Event view'**
  String get accessKindEventView;

  /// No description provided for @accessKindBlocksView.
  ///
  /// In en, this message translates to:
  /// **'Blocks view'**
  String get accessKindBlocksView;

  /// No description provided for @accessKindInvitationFileView.
  ///
  /// In en, this message translates to:
  /// **'Invitation file view'**
  String get accessKindInvitationFileView;

  /// No description provided for @accessKindPhoneSearch.
  ///
  /// In en, this message translates to:
  /// **'Phone search'**
  String get accessKindPhoneSearch;

  /// No description provided for @accessKindDataExport.
  ///
  /// In en, this message translates to:
  /// **'Data export'**
  String get accessKindDataExport;

  /// No description provided for @accessKindDeletion.
  ///
  /// In en, this message translates to:
  /// **'Deletion'**
  String get accessKindDeletion;

  /// No description provided for @accessKindCsvExport.
  ///
  /// In en, this message translates to:
  /// **'CSV export'**
  String get accessKindCsvExport;

  /// No description provided for @accessKindAccessLogView.
  ///
  /// In en, this message translates to:
  /// **'Access log view'**
  String get accessKindAccessLogView;

  /// No description provided for @accessKindUnknown.
  ///
  /// In en, this message translates to:
  /// **'Other access'**
  String get accessKindUnknown;

  /// No description provided for @complianceHomeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to open yet'**
  String get complianceHomeEmptyTitle;

  /// No description provided for @complianceHomeEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'The screens of this section that your role may use will appear here.'**
  String get complianceHomeEmptyDescription;

  /// No description provided for @actionLogSessionEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get actionLogSessionEmergency;

  /// No description provided for @complianceEntryIncidents.
  ///
  /// In en, this message translates to:
  /// **'Security incidents'**
  String get complianceEntryIncidents;

  /// No description provided for @complianceEntryIncidentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Register an incident and follow the countdown to notify the authorized body.'**
  String get complianceEntryIncidentsDescription;

  /// No description provided for @incidentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Security incidents'**
  String get incidentsTitle;

  /// No description provided for @incidentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Personal-data incidents with the deadline to notify the authorized body: one working day after discovery.'**
  String get incidentsDescription;

  /// No description provided for @incidentsTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Security incidents'**
  String get incidentsTableLabel;

  /// No description provided for @incidentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No incidents'**
  String get incidentsEmptyTitle;

  /// No description provided for @incidentsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'No incident has been registered yet.'**
  String get incidentsEmptyDescription;

  /// No description provided for @incidentsEmptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'No incident with this status'**
  String get incidentsEmptyFilteredTitle;

  /// No description provided for @incidentsEmptyFilteredDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose another status.'**
  String get incidentsEmptyFilteredDescription;

  /// No description provided for @incidentsRegister.
  ///
  /// In en, this message translates to:
  /// **'Register incident'**
  String get incidentsRegister;

  /// No description provided for @incidentsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get incidentsFilterAll;

  /// No description provided for @incidentsColumnNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get incidentsColumnNumber;

  /// No description provided for @incidentsColumnTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get incidentsColumnTitle;

  /// No description provided for @incidentsColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get incidentsColumnStatus;

  /// No description provided for @incidentsColumnDiscovered.
  ///
  /// In en, this message translates to:
  /// **'Discovered'**
  String get incidentsColumnDiscovered;

  /// No description provided for @incidentsColumnDeadline.
  ///
  /// In en, this message translates to:
  /// **'Authority deadline'**
  String get incidentsColumnDeadline;

  /// No description provided for @incidentsColumnActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get incidentsColumnActions;

  /// No description provided for @incidentsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get incidentsOpen;

  /// No description provided for @incidentsOpenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open incident {number}'**
  String incidentsOpenSemantics(String number);

  /// No description provided for @incidentsOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get incidentsOverdue;

  /// No description provided for @incidentsImmutableTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident entries cannot be changed'**
  String get incidentsImmutableTitle;

  /// No description provided for @incidentsImmutableMessage.
  ///
  /// In en, this message translates to:
  /// **'Every change is a new entry in the step log. An incident can be neither edited nor deleted.'**
  String get incidentsImmutableMessage;

  /// No description provided for @incidentStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get incidentStatusOpen;

  /// No description provided for @incidentStatusContained.
  ///
  /// In en, this message translates to:
  /// **'Contained'**
  String get incidentStatusContained;

  /// No description provided for @incidentStatusAuthorityNotified.
  ///
  /// In en, this message translates to:
  /// **'Authority notified'**
  String get incidentStatusAuthorityNotified;

  /// No description provided for @incidentStatusUsersNotified.
  ///
  /// In en, this message translates to:
  /// **'Users notified'**
  String get incidentStatusUsersNotified;

  /// No description provided for @incidentStatusRemediated.
  ///
  /// In en, this message translates to:
  /// **'Remediated'**
  String get incidentStatusRemediated;

  /// No description provided for @incidentStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get incidentStatusClosed;

  /// No description provided for @incidentClassificationUndetermined.
  ///
  /// In en, this message translates to:
  /// **'Not assessed yet'**
  String get incidentClassificationUndetermined;

  /// No description provided for @incidentClassificationPersonalDataBreach.
  ///
  /// In en, this message translates to:
  /// **'Personal-data breach'**
  String get incidentClassificationPersonalDataBreach;

  /// No description provided for @incidentClassificationNotBreach.
  ///
  /// In en, this message translates to:
  /// **'Not a personal-data breach'**
  String get incidentClassificationNotBreach;

  /// No description provided for @incidentRegisteredMessage.
  ///
  /// In en, this message translates to:
  /// **'Incident {number} registered. Authority deadline: {deadline}.'**
  String incidentRegisteredMessage(String number, String deadline);

  /// No description provided for @incidentErrorFutureDiscovery.
  ///
  /// In en, this message translates to:
  /// **'The discovery time cannot be in the future.'**
  String get incidentErrorFutureDiscovery;

  /// No description provided for @incidentErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This incident no longer exists.'**
  String get incidentErrorNotFound;

  /// No description provided for @incidentErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Check the form: some values are missing or too long.'**
  String get incidentErrorValidation;

  /// No description provided for @incidentErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not register'**
  String get incidentErrorTitle;

  /// No description provided for @incidentRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Register an incident'**
  String get incidentRegisterTitle;

  /// No description provided for @incidentRegisterDescription.
  ///
  /// In en, this message translates to:
  /// **'Record what is known now. The time to notify the authorized body counts from the discovery time.'**
  String get incidentRegisterDescription;

  /// No description provided for @incidentRegisterSubmit.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get incidentRegisterSubmit;

  /// No description provided for @incidentRegisterCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get incidentRegisterCancel;

  /// No description provided for @incidentRegisterConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get incidentRegisterConfirm;

  /// No description provided for @incidentFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get incidentFieldTitle;

  /// No description provided for @incidentFieldTitleHelper.
  ///
  /// In en, this message translates to:
  /// **'A short name, 3 to 200 characters.'**
  String get incidentFieldTitleHelper;

  /// No description provided for @incidentFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get incidentFieldDescription;

  /// No description provided for @incidentFieldDescriptionHelper.
  ///
  /// In en, this message translates to:
  /// **'What happened, 10 to 4000 characters.'**
  String get incidentFieldDescriptionHelper;

  /// No description provided for @incidentFieldDiscoveredDate.
  ///
  /// In en, this message translates to:
  /// **'Discovery date'**
  String get incidentFieldDiscoveredDate;

  /// No description provided for @incidentFieldDiscoveredTime.
  ///
  /// In en, this message translates to:
  /// **'Discovery time'**
  String get incidentFieldDiscoveredTime;

  /// No description provided for @incidentFieldResponsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible person'**
  String get incidentFieldResponsible;

  /// No description provided for @incidentFieldSystems.
  ///
  /// In en, this message translates to:
  /// **'Systems'**
  String get incidentFieldSystems;

  /// No description provided for @incidentFieldSystemsHelper.
  ///
  /// In en, this message translates to:
  /// **'The affected systems, separated by commas.'**
  String get incidentFieldSystemsHelper;

  /// No description provided for @incidentFieldCategories.
  ///
  /// In en, this message translates to:
  /// **'Data categories'**
  String get incidentFieldCategories;

  /// No description provided for @incidentFieldCategoriesHelper.
  ///
  /// In en, this message translates to:
  /// **'For example e-mail, phone number. Separated by commas.'**
  String get incidentFieldCategoriesHelper;

  /// No description provided for @incidentFieldSubjects.
  ///
  /// In en, this message translates to:
  /// **'Approximate number of people'**
  String get incidentFieldSubjects;

  /// No description provided for @incidentFieldSubjectsHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty when it is not known yet.'**
  String get incidentFieldSubjectsHelper;

  /// No description provided for @incidentFieldConsequences.
  ///
  /// In en, this message translates to:
  /// **'Possible consequences'**
  String get incidentFieldConsequences;

  /// No description provided for @incidentFieldErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter 3 to 200 characters.'**
  String get incidentFieldErrorTitle;

  /// No description provided for @incidentFieldErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter 10 to 4000 characters.'**
  String get incidentFieldErrorDescription;

  /// No description provided for @incidentFieldErrorResponsible.
  ///
  /// In en, this message translates to:
  /// **'Enter 2 to 200 characters.'**
  String get incidentFieldErrorResponsible;

  /// No description provided for @incidentFieldErrorSystems.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one system, up to 100 characters each.'**
  String get incidentFieldErrorSystems;

  /// No description provided for @incidentFieldErrorCategories.
  ///
  /// In en, this message translates to:
  /// **'Each category can have up to 100 characters.'**
  String get incidentFieldErrorCategories;

  /// No description provided for @incidentFieldErrorSubjects.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number, 0 or more.'**
  String get incidentFieldErrorSubjects;

  /// No description provided for @incidentFieldErrorConsequences.
  ///
  /// In en, this message translates to:
  /// **'Enter up to 4000 characters.'**
  String get incidentFieldErrorConsequences;

  /// No description provided for @incidentFieldErrorDiscovered.
  ///
  /// In en, this message translates to:
  /// **'The discovery time cannot be in the future.'**
  String get incidentFieldErrorDiscovered;

  /// No description provided for @incidentScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident {number}'**
  String incidentScreenTitle(String number);

  /// No description provided for @incidentFactStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get incidentFactStatus;

  /// No description provided for @incidentFactClassification.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get incidentFactClassification;

  /// No description provided for @incidentFactDiscovered.
  ///
  /// In en, this message translates to:
  /// **'Discovered'**
  String get incidentFactDiscovered;

  /// No description provided for @incidentFactRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get incidentFactRegistered;

  /// No description provided for @incidentFactRegisteredBy.
  ///
  /// In en, this message translates to:
  /// **'Registered by'**
  String get incidentFactRegisteredBy;

  /// No description provided for @incidentFactResponsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible person'**
  String get incidentFactResponsible;

  /// No description provided for @incidentFactSystems.
  ///
  /// In en, this message translates to:
  /// **'Systems'**
  String get incidentFactSystems;

  /// No description provided for @incidentFactCategories.
  ///
  /// In en, this message translates to:
  /// **'Data categories'**
  String get incidentFactCategories;

  /// No description provided for @incidentFactSubjects.
  ///
  /// In en, this message translates to:
  /// **'Approximate number of people'**
  String get incidentFactSubjects;

  /// No description provided for @incidentFactConsequences.
  ///
  /// In en, this message translates to:
  /// **'Possible consequences'**
  String get incidentFactConsequences;

  /// No description provided for @incidentFactDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get incidentFactDescription;

  /// No description provided for @incidentFactAuthorityDeadline.
  ///
  /// In en, this message translates to:
  /// **'Authority deadline'**
  String get incidentFactAuthorityDeadline;

  /// No description provided for @incidentFactAuthorityNotified.
  ///
  /// In en, this message translates to:
  /// **'Authority notified'**
  String get incidentFactAuthorityNotified;

  /// No description provided for @incidentFactUsersNotified.
  ///
  /// In en, this message translates to:
  /// **'Users notified'**
  String get incidentFactUsersNotified;

  /// No description provided for @incidentFactAlert.
  ///
  /// In en, this message translates to:
  /// **'75 % alert raised'**
  String get incidentFactAlert;

  /// No description provided for @incidentFactNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get incidentFactNotYet;

  /// No description provided for @incidentDeadlineOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'The authority deadline has passed'**
  String get incidentDeadlineOverdueTitle;

  /// No description provided for @incidentDeadlineOverdueMessage.
  ///
  /// In en, this message translates to:
  /// **'Tell the authorized body now and record the step. The deadline was {deadline}.'**
  String incidentDeadlineOverdueMessage(String deadline);

  /// No description provided for @incidentDeadlineAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Over 75 % of the time has passed'**
  String get incidentDeadlineAlertTitle;

  /// No description provided for @incidentDeadlineAlertMessage.
  ///
  /// In en, this message translates to:
  /// **'The authorized body has not been notified yet. The deadline is {deadline}.'**
  String incidentDeadlineAlertMessage(String deadline);

  /// No description provided for @incidentLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the incident'**
  String get incidentLoading;
}

class _AdminComplianceLocalizationsDelegate
    extends LocalizationsDelegate<AdminComplianceLocalizations> {
  const _AdminComplianceLocalizationsDelegate();

  @override
  Future<AdminComplianceLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminComplianceLocalizations>(
      lookupAdminComplianceLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminComplianceLocalizationsDelegate old) => false;
}

AdminComplianceLocalizations lookupAdminComplianceLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminComplianceLocalizationsEn();
    case 'kk':
      return AdminComplianceLocalizationsKk();
    case 'ru':
      return AdminComplianceLocalizationsRu();
  }

  throw FlutterError(
    'AdminComplianceLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
