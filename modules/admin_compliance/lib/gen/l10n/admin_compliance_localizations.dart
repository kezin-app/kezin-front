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
