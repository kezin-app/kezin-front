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
  /// **'—'**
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
  /// **'The whole code, for example reports.case.replied.'**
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

  /// No description provided for @complianceEntryLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal documents'**
  String get complianceEntryLegal;

  /// No description provided for @complianceEntryLegalDescription.
  ///
  /// In en, this message translates to:
  /// **'Versions of the terms, policies and consents in Kazakh, Russian and English.'**
  String get complianceEntryLegalDescription;

  /// No description provided for @legalTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal documents'**
  String get legalTitle;

  /// No description provided for @legalDescription.
  ///
  /// In en, this message translates to:
  /// **'Every version of every document. Open a version to write its texts, announce it or publish it.'**
  String get legalDescription;

  /// No description provided for @legalDescriptionReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Every version of every document. Your role reads them and cannot change them.'**
  String get legalDescriptionReadOnly;

  /// No description provided for @legalTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Versions of legal documents'**
  String get legalTableLabel;

  /// No description provided for @legalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No versions yet'**
  String get legalEmptyTitle;

  /// No description provided for @legalEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a draft to start a document.'**
  String get legalEmptyDescription;

  /// No description provided for @legalEmptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches the filters'**
  String get legalEmptyFilteredTitle;

  /// No description provided for @legalNewVersion.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get legalNewVersion;

  /// No description provided for @legalFilterType.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get legalFilterType;

  /// No description provided for @legalFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get legalFilterStatus;

  /// No description provided for @legalColumnType.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get legalColumnType;

  /// No description provided for @legalColumnVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get legalColumnVersion;

  /// No description provided for @legalColumnState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get legalColumnState;

  /// No description provided for @legalColumnEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective'**
  String get legalColumnEffective;

  /// No description provided for @legalColumnConsent.
  ///
  /// In en, this message translates to:
  /// **'New consent'**
  String get legalColumnConsent;

  /// No description provided for @legalColumnLanguages.
  ///
  /// In en, this message translates to:
  /// **'Texts'**
  String get legalColumnLanguages;

  /// No description provided for @legalConsentAsked.
  ///
  /// In en, this message translates to:
  /// **'Users are asked'**
  String get legalConsentAsked;

  /// No description provided for @legalConsentNotAsked.
  ///
  /// In en, this message translates to:
  /// **'Not asked'**
  String get legalConsentNotAsked;

  /// No description provided for @legalTypeTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get legalTypeTermsOfService;

  /// No description provided for @legalTypePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get legalTypePrivacyPolicy;

  /// No description provided for @legalTypePersonalDataConsent.
  ///
  /// In en, this message translates to:
  /// **'Consent to personal data processing'**
  String get legalTypePersonalDataConsent;

  /// No description provided for @legalTypeConsentC2Location.
  ///
  /// In en, this message translates to:
  /// **'Location consent'**
  String get legalTypeConsentC2Location;

  /// No description provided for @legalTypeConsentC5Marketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing consent'**
  String get legalTypeConsentC5Marketing;

  /// No description provided for @legalTypeCommunityRules.
  ///
  /// In en, this message translates to:
  /// **'Community rules'**
  String get legalTypeCommunityRules;

  /// No description provided for @legalTypeOrganizerTerms.
  ///
  /// In en, this message translates to:
  /// **'Organizer terms'**
  String get legalTypeOrganizerTerms;

  /// No description provided for @legalTypeModerationPolicy.
  ///
  /// In en, this message translates to:
  /// **'Moderation policy'**
  String get legalTypeModerationPolicy;

  /// No description provided for @legalStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get legalStatusDraft;

  /// No description provided for @legalStatusAnnounced.
  ///
  /// In en, this message translates to:
  /// **'Announced'**
  String get legalStatusAnnounced;

  /// No description provided for @legalStatusEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective'**
  String get legalStatusEffective;

  /// No description provided for @legalStatusSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Superseded'**
  String get legalStatusSuperseded;

  /// No description provided for @legalLanguageKk.
  ///
  /// In en, this message translates to:
  /// **'Kazakh (KK)'**
  String get legalLanguageKk;

  /// No description provided for @legalLanguageRu.
  ///
  /// In en, this message translates to:
  /// **'Russian (RU)'**
  String get legalLanguageRu;

  /// No description provided for @legalLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English (EN)'**
  String get legalLanguageEn;

  /// No description provided for @legalLanguageSwitch.
  ///
  /// In en, this message translates to:
  /// **'Language of the text'**
  String get legalLanguageSwitch;

  /// No description provided for @legalErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save'**
  String get legalErrorTitle;

  /// No description provided for @legalErrorVersionExists.
  ///
  /// In en, this message translates to:
  /// **'This version already exists for the document.'**
  String get legalErrorVersionExists;

  /// No description provided for @legalErrorVersionNotIncreasing.
  ///
  /// In en, this message translates to:
  /// **'The version must be greater than every existing version of the document.'**
  String get legalErrorVersionNotIncreasing;

  /// No description provided for @legalErrorTextsMissing.
  ///
  /// In en, this message translates to:
  /// **'Write the Kazakh and Russian texts first.'**
  String get legalErrorTextsMissing;

  /// No description provided for @legalErrorNoticeTooShort.
  ///
  /// In en, this message translates to:
  /// **'The version must take effect at least 10 calendar days from now.'**
  String get legalErrorNoticeTooShort;

  /// No description provided for @legalErrorAlreadyAnnounced.
  ///
  /// In en, this message translates to:
  /// **'Another version of this document is already announced.'**
  String get legalErrorAlreadyAnnounced;

  /// No description provided for @legalErrorNotDraft.
  ///
  /// In en, this message translates to:
  /// **'Only a draft can be changed. The page shows the current state.'**
  String get legalErrorNotDraft;

  /// No description provided for @legalErrorNotFirstVersion.
  ///
  /// In en, this message translates to:
  /// **'Only the first version of a document can be published at once. Announce this one instead.'**
  String get legalErrorNotFirstVersion;

  /// No description provided for @legalErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This version no longer exists.'**
  String get legalErrorNotFound;

  /// No description provided for @legalNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Version not found'**
  String get legalNotFoundTitle;

  /// No description provided for @legalNotFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'The address names no version of a legal document.'**
  String get legalNotFoundDescription;

  /// No description provided for @legalNotFoundBack.
  ///
  /// In en, this message translates to:
  /// **'Back to documents'**
  String get legalNotFoundBack;

  /// No description provided for @legalErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some fields are not valid. Correct them and try again.'**
  String get legalErrorValidation;

  /// No description provided for @legalCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get legalCreateTitle;

  /// No description provided for @legalCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'Creates a draft. Write its texts next.'**
  String get legalCreateDescription;

  /// No description provided for @legalCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create draft'**
  String get legalCreateAction;

  /// No description provided for @legalCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get legalCancel;

  /// No description provided for @legalCreateTypeError.
  ///
  /// In en, this message translates to:
  /// **'Choose a document.'**
  String get legalCreateTypeError;

  /// No description provided for @legalCreateVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get legalCreateVersionLabel;

  /// No description provided for @legalCreateVersionHelper.
  ///
  /// In en, this message translates to:
  /// **'Major and minor, for example 1.1. It must be greater than every existing version.'**
  String get legalCreateVersionHelper;

  /// No description provided for @legalCreateVersionError.
  ///
  /// In en, this message translates to:
  /// **'Enter the version as two numbers, for example 1.1.'**
  String get legalCreateVersionError;

  /// No description provided for @legalReconsentLabel.
  ///
  /// In en, this message translates to:
  /// **'Ask users for new consent'**
  String get legalReconsentLabel;

  /// No description provided for @legalReconsentDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose it for a material change: users are asked at the next launch or sign-in.'**
  String get legalReconsentDescription;

  /// No description provided for @legalVersionHeading.
  ///
  /// In en, this message translates to:
  /// **'{type} {version}'**
  String legalVersionHeading(String type, String version);

  /// No description provided for @legalFactAnnounced.
  ///
  /// In en, this message translates to:
  /// **'Announced'**
  String get legalFactAnnounced;

  /// No description provided for @legalFactEffective.
  ///
  /// In en, this message translates to:
  /// **'Takes effect'**
  String get legalFactEffective;

  /// No description provided for @legalFactSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Superseded'**
  String get legalFactSuperseded;

  /// No description provided for @legalAuthoritativeTitle.
  ///
  /// In en, this message translates to:
  /// **'Kazakh and Russian are authoritative'**
  String get legalAuthoritativeTitle;

  /// No description provided for @legalAuthoritativeMessage.
  ///
  /// In en, this message translates to:
  /// **'The English text is a courtesy translation.'**
  String get legalAuthoritativeMessage;

  /// No description provided for @legalTextsMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Texts are missing'**
  String get legalTextsMissingTitle;

  /// No description provided for @legalTextsMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'Write the Kazakh and Russian texts before you announce or publish this version.'**
  String get legalTextsMissingMessage;

  /// No description provided for @legalTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get legalTextTitle;

  /// No description provided for @legalTextSummary.
  ///
  /// In en, this message translates to:
  /// **'Short summary of the key terms'**
  String get legalTextSummary;

  /// No description provided for @legalTextSummaryHelper.
  ///
  /// In en, this message translates to:
  /// **'What users see before they open the full text.'**
  String get legalTextSummaryHelper;

  /// No description provided for @legalTextBody.
  ///
  /// In en, this message translates to:
  /// **'Full text'**
  String get legalTextBody;

  /// No description provided for @legalTextBodyHelper.
  ///
  /// In en, this message translates to:
  /// **'Markdown.'**
  String get legalTextBodyHelper;

  /// No description provided for @legalTextRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get legalTextRequired;

  /// No description provided for @legalTextSave.
  ///
  /// In en, this message translates to:
  /// **'Save text ({language})'**
  String legalTextSave(String language);

  /// No description provided for @legalTextSaved.
  ///
  /// In en, this message translates to:
  /// **'Text saved.'**
  String get legalTextSaved;

  /// No description provided for @legalTextMissing.
  ///
  /// In en, this message translates to:
  /// **'There is no text in this language yet.'**
  String get legalTextMissing;

  /// No description provided for @legalAnnounceTitle.
  ///
  /// In en, this message translates to:
  /// **'Announce {type} {version}'**
  String legalAnnounceTitle(String type, String version);

  /// No description provided for @legalAnnounceDescription.
  ///
  /// In en, this message translates to:
  /// **'Users get a notice. The version takes effect on the day you choose, at least 10 calendar days from now.'**
  String get legalAnnounceDescription;

  /// No description provided for @legalAnnounceAction.
  ///
  /// In en, this message translates to:
  /// **'Announce'**
  String get legalAnnounceAction;

  /// No description provided for @legalAnnounceDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Effective date'**
  String get legalAnnounceDateLabel;

  /// No description provided for @legalAnnounceDateHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 10 calendar days from now.'**
  String get legalAnnounceDateHelper;

  /// No description provided for @legalAnnounceDateError.
  ///
  /// In en, this message translates to:
  /// **'Choose a date at least 10 calendar days from now.'**
  String get legalAnnounceDateError;

  /// No description provided for @legalPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish {type} {version} now'**
  String legalPublishTitle(String type, String version);

  /// No description provided for @legalPublishDescription.
  ///
  /// In en, this message translates to:
  /// **'This is the first version of the document, so it takes effect at once. This cannot be undone.'**
  String get legalPublishDescription;

  /// No description provided for @legalPublishAction.
  ///
  /// In en, this message translates to:
  /// **'Publish now'**
  String get legalPublishAction;

  /// No description provided for @complianceEntryAppConfig.
  ///
  /// In en, this message translates to:
  /// **'App versions'**
  String get complianceEntryAppConfig;

  /// No description provided for @complianceEntryAppConfigDescription.
  ///
  /// In en, this message translates to:
  /// **'The latest and minimum app version per platform.'**
  String get complianceEntryAppConfigDescription;

  /// No description provided for @appConfigUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get appConfigUpdated;

  /// No description provided for @appConfigUrlError.
  ///
  /// In en, this message translates to:
  /// **'Enter a web address that starts with https:// or http://.'**
  String get appConfigUrlError;

  /// No description provided for @appConfigErrorVersionOrder.
  ///
  /// In en, this message translates to:
  /// **'The minimum version cannot be above the latest version.'**
  String get appConfigErrorVersionOrder;

  /// No description provided for @appConfigErrorKeyUnknown.
  ///
  /// In en, this message translates to:
  /// **'This parameter does not exist.'**
  String get appConfigErrorKeyUnknown;

  /// No description provided for @appConfigErrorValueType.
  ///
  /// In en, this message translates to:
  /// **'The value does not fit the type of this parameter.'**
  String get appConfigErrorValueType;

  /// No description provided for @appConfigErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some fields are not valid. Correct them and try again.'**
  String get appConfigErrorValidation;

  /// No description provided for @appPlatformIos.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get appPlatformIos;

  /// No description provided for @appPlatformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get appPlatformAndroid;

  /// No description provided for @appPlatformWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get appPlatformWeb;

  /// No description provided for @appVersionsTitle.
  ///
  /// In en, this message translates to:
  /// **'App versions'**
  String get appVersionsTitle;

  /// No description provided for @appVersionsMandatoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Raising the minimum makes the update mandatory'**
  String get appVersionsMandatoryTitle;

  /// No description provided for @appVersionsMandatoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Installs older than the minimum version must update before they do anything else. An update to the latest version stays optional.'**
  String get appVersionsMandatoryMessage;

  /// No description provided for @appVersionEdit.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get appVersionEdit;

  /// No description provided for @appVersionEditSemantics.
  ///
  /// In en, this message translates to:
  /// **'Change the versions of {platform}'**
  String appVersionEditSemantics(String platform);

  /// No description provided for @appVersionLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest version'**
  String get appVersionLatest;

  /// No description provided for @appVersionMinimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum version'**
  String get appVersionMinimum;

  /// No description provided for @appVersionStoreUrl.
  ///
  /// In en, this message translates to:
  /// **'Store address'**
  String get appVersionStoreUrl;

  /// No description provided for @appVersionDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Versions of {platform}'**
  String appVersionDialogTitle(String platform);

  /// No description provided for @appVersionDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Raising the minimum version makes the update mandatory for older installs.'**
  String get appVersionDialogDescription;

  /// No description provided for @appVersionSave.
  ///
  /// In en, this message translates to:
  /// **'Save versions'**
  String get appVersionSave;

  /// No description provided for @appVersionFormatHelper.
  ///
  /// In en, this message translates to:
  /// **'Three numbers, for example 1.4.0.'**
  String get appVersionFormatHelper;

  /// No description provided for @appVersionMinimumHelper.
  ///
  /// In en, this message translates to:
  /// **'Three numbers, for example 1.2.0. Not above the latest version.'**
  String get appVersionMinimumHelper;

  /// No description provided for @appVersionFormatError.
  ///
  /// In en, this message translates to:
  /// **'Enter the version as three numbers, for example 1.4.0.'**
  String get appVersionFormatError;

  /// No description provided for @complianceEntryServerConfig.
  ///
  /// In en, this message translates to:
  /// **'Parameters and working days'**
  String get complianceEntryServerConfig;

  /// No description provided for @complianceEntryServerConfigDescription.
  ///
  /// In en, this message translates to:
  /// **'Tunable server parameters and the working-day calendar behind the deadlines.'**
  String get complianceEntryServerConfigDescription;

  /// No description provided for @serverConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Parameters and working days'**
  String get serverConfigTitle;

  /// No description provided for @serverConfigTabParameters.
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get serverConfigTabParameters;

  /// No description provided for @serverConfigTabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Working days'**
  String get serverConfigTabCalendar;

  /// No description provided for @parametersReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Some events always stay in review'**
  String get parametersReviewTitle;

  /// No description provided for @parametersReviewMessage.
  ///
  /// In en, this message translates to:
  /// **'Whatever the pilot review is set to, two-person events, gender-restricted events and events with an ambiguous match stay in review.'**
  String get parametersReviewMessage;

  /// No description provided for @parametersTitle.
  ///
  /// In en, this message translates to:
  /// **'Server parameters'**
  String get parametersTitle;

  /// No description provided for @parametersDescription.
  ///
  /// In en, this message translates to:
  /// **'Change a value to tune the server. Every change is logged with its reason.'**
  String get parametersDescription;

  /// No description provided for @parametersDescriptionReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Your role reads the parameters and cannot change them.'**
  String get parametersDescriptionReadOnly;

  /// No description provided for @parametersTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Server parameters'**
  String get parametersTableLabel;

  /// No description provided for @parametersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No parameters'**
  String get parametersEmptyTitle;

  /// No description provided for @parametersEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Parameters appear here once a module adds them.'**
  String get parametersEmptyDescription;

  /// No description provided for @parametersColumnKey.
  ///
  /// In en, this message translates to:
  /// **'Parameter'**
  String get parametersColumnKey;

  /// No description provided for @parametersColumnDescription.
  ///
  /// In en, this message translates to:
  /// **'What it does'**
  String get parametersColumnDescription;

  /// No description provided for @parametersColumnValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get parametersColumnValue;

  /// No description provided for @parameterOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get parameterOn;

  /// No description provided for @parameterOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get parameterOff;

  /// No description provided for @parameterEditSemantics.
  ///
  /// In en, this message translates to:
  /// **'Change {key}'**
  String parameterEditSemantics(String key);

  /// No description provided for @parameterDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Change {key}'**
  String parameterDialogTitle(String key);

  /// No description provided for @parameterSave.
  ///
  /// In en, this message translates to:
  /// **'Save value'**
  String get parameterSave;

  /// No description provided for @parameterEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get parameterEnabled;

  /// No description provided for @parameterValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get parameterValue;

  /// No description provided for @parameterNumberError.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number.'**
  String get parameterNumberError;

  /// No description provided for @parameterReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get parameterReason;

  /// No description provided for @parameterReasonHelper.
  ///
  /// In en, this message translates to:
  /// **'5 to 1000 characters. It is kept in the action log.'**
  String get parameterReasonHelper;

  /// No description provided for @parameterReasonError.
  ///
  /// In en, this message translates to:
  /// **'Write a reason of 5 to 1000 characters.'**
  String get parameterReasonError;

  /// No description provided for @calendarAppliesTitle.
  ///
  /// In en, this message translates to:
  /// **'A change applies from now on'**
  String get calendarAppliesTitle;

  /// No description provided for @calendarAppliesMessage.
  ///
  /// In en, this message translates to:
  /// **'It applies to deadlines computed after the change. Deadlines already stored are not recomputed.'**
  String get calendarAppliesMessage;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Working-day calendar'**
  String get calendarTitle;

  /// No description provided for @calendarDescription.
  ///
  /// In en, this message translates to:
  /// **'Days that differ from Monday to Friday: holidays and transferred working days.'**
  String get calendarDescription;

  /// No description provided for @calendarTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Working-day calendar'**
  String get calendarTableLabel;

  /// No description provided for @calendarEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No days marked'**
  String get calendarEmptyTitle;

  /// No description provided for @calendarEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Every day follows Monday to Friday.'**
  String get calendarEmptyDescription;

  /// No description provided for @calendarColumnDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get calendarColumnDay;

  /// No description provided for @calendarColumnState.
  ///
  /// In en, this message translates to:
  /// **'Kind of day'**
  String get calendarColumnState;

  /// No description provided for @calendarColumnNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get calendarColumnNote;

  /// No description provided for @calendarWorking.
  ///
  /// In en, this message translates to:
  /// **'Working day'**
  String get calendarWorking;

  /// No description provided for @calendarNonWorking.
  ///
  /// In en, this message translates to:
  /// **'Non-working day'**
  String get calendarNonWorking;

  /// No description provided for @calendarMarkDay.
  ///
  /// In en, this message translates to:
  /// **'Mark a day'**
  String get calendarMarkDay;

  /// No description provided for @calendarEditSemantics.
  ///
  /// In en, this message translates to:
  /// **'Change {day}'**
  String calendarEditSemantics(String day);

  /// No description provided for @calendarDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark a day'**
  String get calendarDialogTitle;

  /// No description provided for @calendarSave.
  ///
  /// In en, this message translates to:
  /// **'Save day'**
  String get calendarSave;

  /// No description provided for @calendarDayError.
  ///
  /// In en, this message translates to:
  /// **'Enter a date.'**
  String get calendarDayError;

  /// No description provided for @calendarNoteError.
  ///
  /// In en, this message translates to:
  /// **'The note can have up to 200 characters.'**
  String get calendarNoteError;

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

  /// No description provided for @incidentNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident not found'**
  String get incidentNotFoundTitle;

  /// No description provided for @incidentNotFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'The address names no incident.'**
  String get incidentNotFoundDescription;

  /// No description provided for @incidentNotFoundBack.
  ///
  /// In en, this message translates to:
  /// **'Back to incidents'**
  String get incidentNotFoundBack;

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

  /// No description provided for @incidentStepKindContain.
  ///
  /// In en, this message translates to:
  /// **'Contain the incident'**
  String get incidentStepKindContain;

  /// No description provided for @incidentStepKindAssess.
  ///
  /// In en, this message translates to:
  /// **'Assess the data affected'**
  String get incidentStepKindAssess;

  /// No description provided for @incidentStepKindNotifyAuthority.
  ///
  /// In en, this message translates to:
  /// **'Notify the authorized body'**
  String get incidentStepKindNotifyAuthority;

  /// No description provided for @incidentStepKindNotifyUsers.
  ///
  /// In en, this message translates to:
  /// **'Notify affected users'**
  String get incidentStepKindNotifyUsers;

  /// No description provided for @incidentStepKindRemediate.
  ///
  /// In en, this message translates to:
  /// **'Remediate'**
  String get incidentStepKindRemediate;

  /// No description provided for @incidentStepKindDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get incidentStepKindDocument;

  /// No description provided for @incidentStepKindNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get incidentStepKindNote;

  /// No description provided for @incidentChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get incidentChecklistTitle;

  /// No description provided for @incidentChecklistNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get incidentChecklistNotDone;

  /// No description provided for @incidentChecklistDoneAt.
  ///
  /// In en, this message translates to:
  /// **'Done {time}'**
  String incidentChecklistDoneAt(String time);

  /// No description provided for @incidentStepRecord.
  ///
  /// In en, this message translates to:
  /// **'Record step'**
  String get incidentStepRecord;

  /// No description provided for @incidentStepRecordSemantics.
  ///
  /// In en, this message translates to:
  /// **'Record the step: {step}'**
  String incidentStepRecordSemantics(String step);

  /// No description provided for @incidentLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Step log'**
  String get incidentLogTitle;

  /// No description provided for @incidentLogDescription.
  ///
  /// In en, this message translates to:
  /// **'Every entry is kept as recorded. Add a note to remark on or correct an earlier entry.'**
  String get incidentLogDescription;

  /// No description provided for @incidentLogDescriptionClosed.
  ///
  /// In en, this message translates to:
  /// **'Every entry is kept as recorded.'**
  String get incidentLogDescriptionClosed;

  /// No description provided for @incidentLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No step has been recorded yet.'**
  String get incidentLogEmpty;

  /// No description provided for @incidentLogAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get incidentLogAddNote;

  /// No description provided for @incidentLogEntry.
  ///
  /// In en, this message translates to:
  /// **'{step}, {time}, by {who}'**
  String incidentLogEntry(String step, String time, String who);

  /// No description provided for @incidentLogEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence: {reference}'**
  String incidentLogEvidence(String reference);

  /// No description provided for @incidentLogClassification.
  ///
  /// In en, this message translates to:
  /// **'Assessment: {value}'**
  String incidentLogClassification(String value);

  /// No description provided for @incidentStepDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Record: {step}'**
  String incidentStepDialogTitle(String step);

  /// No description provided for @incidentStepDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'The entry is added to the log with the time and evidence. It cannot be changed afterwards.'**
  String get incidentStepDialogDescription;

  /// No description provided for @incidentNoteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get incidentNoteDialogTitle;

  /// No description provided for @incidentNoteDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'A note remarks on or corrects an earlier entry. The earlier entry stays as it was.'**
  String get incidentNoteDialogDescription;

  /// No description provided for @incidentStepDoneDate.
  ///
  /// In en, this message translates to:
  /// **'Date done'**
  String get incidentStepDoneDate;

  /// No description provided for @incidentStepDoneTime.
  ///
  /// In en, this message translates to:
  /// **'Time done'**
  String get incidentStepDoneTime;

  /// No description provided for @incidentStepEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence reference'**
  String get incidentStepEvidence;

  /// No description provided for @incidentStepEvidenceHelper.
  ///
  /// In en, this message translates to:
  /// **'A link, a ticket or a file name, up to 500 characters.'**
  String get incidentStepEvidenceHelper;

  /// No description provided for @incidentStepNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get incidentStepNote;

  /// No description provided for @incidentStepClassification.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get incidentStepClassification;

  /// No description provided for @incidentStepErrorClassification.
  ///
  /// In en, this message translates to:
  /// **'Choose the assessment.'**
  String get incidentStepErrorClassification;

  /// No description provided for @incidentStepErrorNote.
  ///
  /// In en, this message translates to:
  /// **'Enter a note, up to 4000 characters.'**
  String get incidentStepErrorNote;

  /// No description provided for @incidentStepErrorEvidence.
  ///
  /// In en, this message translates to:
  /// **'Enter up to 500 characters.'**
  String get incidentStepErrorEvidence;

  /// No description provided for @incidentStepSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get incidentStepSubmit;

  /// No description provided for @incidentStepCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get incidentStepCancel;

  /// No description provided for @incidentStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get incidentStepConfirm;

  /// No description provided for @incidentStepErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save'**
  String get incidentStepErrorTitle;

  /// No description provided for @incidentErrorStepOrder.
  ///
  /// In en, this message translates to:
  /// **'Earlier steps are not done yet, or this step is already recorded.'**
  String get incidentErrorStepOrder;

  /// No description provided for @incidentErrorClassificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose whether personal data was affected.'**
  String get incidentErrorClassificationRequired;

  /// No description provided for @incidentErrorClosed.
  ///
  /// In en, this message translates to:
  /// **'This incident is closed and cannot be changed.'**
  String get incidentErrorClosed;

  /// No description provided for @incidentErrorNoticeText.
  ///
  /// In en, this message translates to:
  /// **'Enter the notice text in all three languages.'**
  String get incidentErrorNoticeText;

  /// No description provided for @incidentAuthorityNoticeButton.
  ///
  /// In en, this message translates to:
  /// **'Authority notice'**
  String get incidentAuthorityNoticeButton;

  /// No description provided for @incidentAuthorityNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice to the authorized body'**
  String get incidentAuthorityNoticeTitle;

  /// No description provided for @incidentAuthorityNoticeDescription.
  ///
  /// In en, this message translates to:
  /// **'Prefilled from the incident in Russian and Kazakh. Send it outside the admin panel, then record the step \"Notify the authorized body\".'**
  String get incidentAuthorityNoticeDescription;

  /// No description provided for @incidentAuthorityNoticeOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator: {name}, {contact}'**
  String incidentAuthorityNoticeOperator(String name, String contact);

  /// No description provided for @incidentAuthorityNoticeRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get incidentAuthorityNoticeRu;

  /// No description provided for @incidentAuthorityNoticeKk.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get incidentAuthorityNoticeKk;

  /// No description provided for @incidentAuthorityNoticeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get incidentAuthorityNoticeCopy;

  /// No description provided for @incidentAuthorityNoticeCopySemantics.
  ///
  /// In en, this message translates to:
  /// **'Copy the notice in {language}'**
  String incidentAuthorityNoticeCopySemantics(String language);

  /// No description provided for @incidentAuthorityNoticeCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get incidentAuthorityNoticeCopied;

  /// No description provided for @incidentNotifyButton.
  ///
  /// In en, this message translates to:
  /// **'Notify users'**
  String get incidentNotifyButton;

  /// No description provided for @incidentNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Notify users'**
  String get incidentNotifyTitle;

  /// No description provided for @incidentNotifyDescription.
  ///
  /// In en, this message translates to:
  /// **'The notice is sent in-app and by push, in the language of each recipient. Add an SMS when it is needed.'**
  String get incidentNotifyDescription;

  /// No description provided for @incidentNotifyAudienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Who gets the notice'**
  String get incidentNotifyAudienceLabel;

  /// No description provided for @incidentNotifyAudienceListed.
  ///
  /// In en, this message translates to:
  /// **'Listed users'**
  String get incidentNotifyAudienceListed;

  /// No description provided for @incidentNotifyAudienceAll.
  ///
  /// In en, this message translates to:
  /// **'All active users'**
  String get incidentNotifyAudienceAll;

  /// No description provided for @incidentNotifyUserIds.
  ///
  /// In en, this message translates to:
  /// **'User IDs'**
  String get incidentNotifyUserIds;

  /// No description provided for @incidentNotifyUserIdsHelper.
  ///
  /// In en, this message translates to:
  /// **'One per line or separated by commas.'**
  String get incidentNotifyUserIdsHelper;

  /// No description provided for @incidentNotifyUserIdsError.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one valid user ID (UUID).'**
  String get incidentNotifyUserIdsError;

  /// No description provided for @incidentNotifySms.
  ///
  /// In en, this message translates to:
  /// **'Also send by SMS'**
  String get incidentNotifySms;

  /// No description provided for @incidentNotifySmsHelper.
  ///
  /// In en, this message translates to:
  /// **'In-app and push are always used.'**
  String get incidentNotifySmsHelper;

  /// No description provided for @incidentNotifyTextRu.
  ///
  /// In en, this message translates to:
  /// **'Notice text, Russian'**
  String get incidentNotifyTextRu;

  /// No description provided for @incidentNotifyTextKk.
  ///
  /// In en, this message translates to:
  /// **'Notice text, Kazakh'**
  String get incidentNotifyTextKk;

  /// No description provided for @incidentNotifyTextEn.
  ///
  /// In en, this message translates to:
  /// **'Notice text, English'**
  String get incidentNotifyTextEn;

  /// No description provided for @incidentNotifyTextError.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to 1000 characters.'**
  String get incidentNotifyTextError;

  /// No description provided for @incidentNotifyReview.
  ///
  /// In en, this message translates to:
  /// **'Review and send'**
  String get incidentNotifyReview;

  /// No description provided for @incidentNotifyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Send the notice?'**
  String get incidentNotifyConfirmTitle;

  /// No description provided for @incidentNotifyConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The notice goes to {audience} through {channels} now. It cannot be recalled.'**
  String incidentNotifyConfirmMessage(String audience, String channels);

  /// No description provided for @incidentNotifyConfirmAudienceListed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 listed user} other{{count} listed users}}'**
  String incidentNotifyConfirmAudienceListed(int count);

  /// No description provided for @incidentNotifyConfirmAudienceAll.
  ///
  /// In en, this message translates to:
  /// **'all active users'**
  String get incidentNotifyConfirmAudienceAll;

  /// No description provided for @incidentNotifyChannelsInAppPush.
  ///
  /// In en, this message translates to:
  /// **'in-app and push'**
  String get incidentNotifyChannelsInAppPush;

  /// No description provided for @incidentNotifyChannelsWithSms.
  ///
  /// In en, this message translates to:
  /// **'in-app, push and SMS'**
  String get incidentNotifyChannelsWithSms;

  /// No description provided for @incidentNotifySend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get incidentNotifySend;

  /// No description provided for @incidentNotifyBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get incidentNotifyBack;

  /// No description provided for @incidentNoticesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notices sent to users'**
  String get incidentNoticesTitle;

  /// No description provided for @incidentNoticesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notice has been sent to users yet.'**
  String get incidentNoticesEmpty;

  /// No description provided for @incidentNoticeLine.
  ///
  /// In en, this message translates to:
  /// **'{time}: {audience}, {count, plural, =1{1 recipient} other{{count} recipients}}, {channels}, by {who}'**
  String incidentNoticeLine(
    String time,
    String audience,
    int count,
    String channels,
    String who,
  );

  /// No description provided for @incidentNoticeAudienceListed.
  ///
  /// In en, this message translates to:
  /// **'listed users'**
  String get incidentNoticeAudienceListed;

  /// No description provided for @incidentNoticeAudienceAll.
  ///
  /// In en, this message translates to:
  /// **'all active users'**
  String get incidentNoticeAudienceAll;

  /// No description provided for @incidentChannelInApp.
  ///
  /// In en, this message translates to:
  /// **'in-app'**
  String get incidentChannelInApp;

  /// No description provided for @incidentChannelPush.
  ///
  /// In en, this message translates to:
  /// **'push'**
  String get incidentChannelPush;

  /// No description provided for @incidentChannelSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get incidentChannelSms;

  /// No description provided for @incidentChecklistDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get incidentChecklistDone;

  /// No description provided for @incidentCloseSection.
  ///
  /// In en, this message translates to:
  /// **'Close the incident'**
  String get incidentCloseSection;

  /// No description provided for @incidentCloseSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Close it with the root cause and the fix. A closed incident cannot be reopened, edited or deleted.'**
  String get incidentCloseSectionHint;

  /// No description provided for @incidentCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close incident'**
  String get incidentCloseButton;

  /// No description provided for @incidentCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the incident'**
  String get incidentCloseTitle;

  /// No description provided for @incidentCloseDescription.
  ///
  /// In en, this message translates to:
  /// **'Write the root cause and the fix. After closing, the incident cannot be reopened, edited or deleted.'**
  String get incidentCloseDescription;

  /// No description provided for @incidentCloseNotBreachNote.
  ///
  /// In en, this message translates to:
  /// **'The assessment found no personal data affected. The incident closes as not a personal-data breach, without notifying the authorized body.'**
  String get incidentCloseNotBreachNote;

  /// No description provided for @incidentCloseRootCause.
  ///
  /// In en, this message translates to:
  /// **'Root cause'**
  String get incidentCloseRootCause;

  /// No description provided for @incidentCloseFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get incidentCloseFix;

  /// No description provided for @incidentCloseJustification.
  ///
  /// In en, this message translates to:
  /// **'Why it is not a personal-data breach'**
  String get incidentCloseJustification;

  /// No description provided for @incidentCloseTextHelper.
  ///
  /// In en, this message translates to:
  /// **'5 to 4000 characters.'**
  String get incidentCloseTextHelper;

  /// No description provided for @incidentCloseTextError.
  ///
  /// In en, this message translates to:
  /// **'Enter 5 to 4000 characters.'**
  String get incidentCloseTextError;

  /// No description provided for @incidentCloseSubmit.
  ///
  /// In en, this message translates to:
  /// **'Close incident'**
  String get incidentCloseSubmit;

  /// No description provided for @incidentCloseCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get incidentCloseCancel;

  /// No description provided for @incidentCloseErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not close'**
  String get incidentCloseErrorTitle;

  /// No description provided for @incidentErrorStepsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The incident cannot be closed yet. Missing: {steps}.'**
  String incidentErrorStepsIncomplete(String steps);

  /// No description provided for @incidentErrorStepsIncompleteGeneric.
  ///
  /// In en, this message translates to:
  /// **'The incident cannot be closed yet: some steps are missing.'**
  String get incidentErrorStepsIncompleteGeneric;

  /// No description provided for @incidentClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident closed'**
  String get incidentClosedTitle;

  /// No description provided for @incidentClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'Closed {time} by {who}. It cannot be reopened, edited or deleted.'**
  String incidentClosedMessage(String time, String who);

  /// No description provided for @incidentClosedSection.
  ///
  /// In en, this message translates to:
  /// **'Closing record'**
  String get incidentClosedSection;

  /// No description provided for @incidentFactRootCause.
  ///
  /// In en, this message translates to:
  /// **'Root cause'**
  String get incidentFactRootCause;

  /// No description provided for @incidentFactFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get incidentFactFix;

  /// No description provided for @incidentFactJustification.
  ///
  /// In en, this message translates to:
  /// **'Why it is not a personal-data breach'**
  String get incidentFactJustification;

  /// Error of the incident dialogs when the date or the time field is empty or cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Enter the date and time.'**
  String get incidentErrorDateTimeRequired;

  /// No description provided for @logActionAppConfigsCalendarDayUpdated.
  ///
  /// In en, this message translates to:
  /// **'Calendar day changed'**
  String get logActionAppConfigsCalendarDayUpdated;

  /// No description provided for @logActionAppConfigsMaintenanceWindowUpdated.
  ///
  /// In en, this message translates to:
  /// **'Maintenance window changed'**
  String get logActionAppConfigsMaintenanceWindowUpdated;

  /// No description provided for @logActionAppConfigsParameterUpdated.
  ///
  /// In en, this message translates to:
  /// **'Server parameter changed'**
  String get logActionAppConfigsParameterUpdated;

  /// No description provided for @logActionAppConfigsVersionUpdated.
  ///
  /// In en, this message translates to:
  /// **'App version rule changed'**
  String get logActionAppConfigsVersionUpdated;

  /// No description provided for @logActionAttendancesRecordAdded.
  ///
  /// In en, this message translates to:
  /// **'Attendance record added'**
  String get logActionAttendancesRecordAdded;

  /// No description provided for @logActionAttendancesRecordRemoved.
  ///
  /// In en, this message translates to:
  /// **'Attendance record removed'**
  String get logActionAttendancesRecordRemoved;

  /// No description provided for @logActionAuthStaffSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Staff sign-in'**
  String get logActionAuthStaffSignedIn;

  /// No description provided for @logActionAuthStaffLocked.
  ///
  /// In en, this message translates to:
  /// **'Staff account locked'**
  String get logActionAuthStaffLocked;

  /// No description provided for @logActionIncidentsIncidentCreate.
  ///
  /// In en, this message translates to:
  /// **'Incident registered'**
  String get logActionIncidentsIncidentCreate;

  /// No description provided for @logActionIncidentsIncidentRecordStep.
  ///
  /// In en, this message translates to:
  /// **'Incident step recorded'**
  String get logActionIncidentsIncidentRecordStep;

  /// No description provided for @logActionIncidentsIncidentNotifyUsers.
  ///
  /// In en, this message translates to:
  /// **'Users notified of an incident'**
  String get logActionIncidentsIncidentNotifyUsers;

  /// No description provided for @logActionIncidentsIncidentClose.
  ///
  /// In en, this message translates to:
  /// **'Incident closed'**
  String get logActionIncidentsIncidentClose;

  /// No description provided for @logActionLegalDocumentsVersionCreated.
  ///
  /// In en, this message translates to:
  /// **'Legal document version created'**
  String get logActionLegalDocumentsVersionCreated;

  /// No description provided for @logActionLegalDocumentsVersionTextUpdated.
  ///
  /// In en, this message translates to:
  /// **'Legal document text saved'**
  String get logActionLegalDocumentsVersionTextUpdated;

  /// No description provided for @logActionLegalDocumentsVersionAnnounced.
  ///
  /// In en, this message translates to:
  /// **'Legal document version announced'**
  String get logActionLegalDocumentsVersionAnnounced;

  /// No description provided for @logActionLegalDocumentsVersionPublished.
  ///
  /// In en, this message translates to:
  /// **'Legal document version published'**
  String get logActionLegalDocumentsVersionPublished;

  /// No description provided for @logActionMediaPlacePhotoReserved.
  ///
  /// In en, this message translates to:
  /// **'Place photo upload started'**
  String get logActionMediaPlacePhotoReserved;

  /// No description provided for @logActionMediaPlacePhotoCompleted.
  ///
  /// In en, this message translates to:
  /// **'Place photo uploaded'**
  String get logActionMediaPlacePhotoCompleted;

  /// No description provided for @logActionNotificationsStaffAlertMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Staff alert marked as read'**
  String get logActionNotificationsStaffAlertMarkRead;

  /// No description provided for @logActionNotificationsStaffPushTokenRegister.
  ///
  /// In en, this message translates to:
  /// **'Browser push turned on'**
  String get logActionNotificationsStaffPushTokenRegister;

  /// No description provided for @logActionNotificationsStaffPushTokenDelete.
  ///
  /// In en, this message translates to:
  /// **'Browser push turned off'**
  String get logActionNotificationsStaffPushTokenDelete;

  /// No description provided for @logActionPlacesPlaceCreate.
  ///
  /// In en, this message translates to:
  /// **'Place added'**
  String get logActionPlacesPlaceCreate;

  /// No description provided for @logActionPlacesPlaceUpdate.
  ///
  /// In en, this message translates to:
  /// **'Place changed'**
  String get logActionPlacesPlaceUpdate;

  /// No description provided for @logActionPlacesPlaceArchive.
  ///
  /// In en, this message translates to:
  /// **'Place archived'**
  String get logActionPlacesPlaceArchive;

  /// No description provided for @logActionPlacesPlaceRestore.
  ///
  /// In en, this message translates to:
  /// **'Place restored'**
  String get logActionPlacesPlaceRestore;

  /// No description provided for @logActionReportsCaseRegister.
  ///
  /// In en, this message translates to:
  /// **'Case registered'**
  String get logActionReportsCaseRegister;

  /// No description provided for @logActionReportsCaseTriage.
  ///
  /// In en, this message translates to:
  /// **'Case triaged'**
  String get logActionReportsCaseTriage;

  /// No description provided for @logActionReportsCaseAssign.
  ///
  /// In en, this message translates to:
  /// **'Case assigned'**
  String get logActionReportsCaseAssign;

  /// No description provided for @logActionReportsCaseReply.
  ///
  /// In en, this message translates to:
  /// **'Reply sent on a case'**
  String get logActionReportsCaseReply;

  /// No description provided for @logActionReportsCaseAppealDecision.
  ///
  /// In en, this message translates to:
  /// **'Appeal decided'**
  String get logActionReportsCaseAppealDecision;

  /// No description provided for @logActionReportsCaseRecordPoliceReport.
  ///
  /// In en, this message translates to:
  /// **'Police report recorded'**
  String get logActionReportsCaseRecordPoliceReport;

  /// No description provided for @logActionReportsAgeCheckResolve.
  ///
  /// In en, this message translates to:
  /// **'Age check resolved'**
  String get logActionReportsAgeCheckResolve;

  /// No description provided for @logActionReportsInvitationFileResolve.
  ///
  /// In en, this message translates to:
  /// **'Invitation file decided'**
  String get logActionReportsInvitationFileResolve;

  /// No description provided for @logActionReportsStopWordCreate.
  ///
  /// In en, this message translates to:
  /// **'Stop word added'**
  String get logActionReportsStopWordCreate;

  /// No description provided for @logActionReportsStopWordUpdate.
  ///
  /// In en, this message translates to:
  /// **'Stop word changed'**
  String get logActionReportsStopWordUpdate;

  /// No description provided for @logActionReportsStopWordArchive.
  ///
  /// In en, this message translates to:
  /// **'Stop word archived'**
  String get logActionReportsStopWordArchive;

  /// No description provided for @logActionReportsModerationActionApplied.
  ///
  /// In en, this message translates to:
  /// **'Automatic moderation action'**
  String get logActionReportsModerationActionApplied;

  /// No description provided for @logActionReportsActionApproveEvent.
  ///
  /// In en, this message translates to:
  /// **'Event approved'**
  String get logActionReportsActionApproveEvent;

  /// No description provided for @logActionReportsActionDeclineEvent.
  ///
  /// In en, this message translates to:
  /// **'Event declined'**
  String get logActionReportsActionDeclineEvent;

  /// No description provided for @logActionReportsActionHideContent.
  ///
  /// In en, this message translates to:
  /// **'Content hidden'**
  String get logActionReportsActionHideContent;

  /// No description provided for @logActionReportsActionRemoveContent.
  ///
  /// In en, this message translates to:
  /// **'Content removed'**
  String get logActionReportsActionRemoveContent;

  /// No description provided for @logActionReportsActionHideProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo hidden'**
  String get logActionReportsActionHideProfilePhoto;

  /// No description provided for @logActionReportsActionUnpublishEvent.
  ///
  /// In en, this message translates to:
  /// **'Event unpublished'**
  String get logActionReportsActionUnpublishEvent;

  /// No description provided for @logActionReportsActionCancelEvent.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get logActionReportsActionCancelEvent;

  /// No description provided for @logActionReportsActionWarn.
  ///
  /// In en, this message translates to:
  /// **'Warning issued'**
  String get logActionReportsActionWarn;

  /// No description provided for @logActionReportsActionRestrict.
  ///
  /// In en, this message translates to:
  /// **'Account restricted'**
  String get logActionReportsActionRestrict;

  /// No description provided for @logActionReportsActionSuspend.
  ///
  /// In en, this message translates to:
  /// **'Account suspended'**
  String get logActionReportsActionSuspend;

  /// No description provided for @logActionReportsActionBan.
  ///
  /// In en, this message translates to:
  /// **'Account banned'**
  String get logActionReportsActionBan;

  /// No description provided for @logActionReportsActionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get logActionReportsActionRestore;

  /// No description provided for @logActionReportsActionLiftAutomatedDecision.
  ///
  /// In en, this message translates to:
  /// **'Automated decision lifted'**
  String get logActionReportsActionLiftAutomatedDecision;

  /// No description provided for @logActionUsersAgeReviewDecided.
  ///
  /// In en, this message translates to:
  /// **'Age review decided'**
  String get logActionUsersAgeReviewDecided;

  /// No description provided for @logActionUsersCommercialBadgeSet.
  ///
  /// In en, this message translates to:
  /// **'Commercial badge changed'**
  String get logActionUsersCommercialBadgeSet;

  /// No description provided for @logActionUsersDataSubjectRequestCreated.
  ///
  /// In en, this message translates to:
  /// **'Data request registered'**
  String get logActionUsersDataSubjectRequestCreated;

  /// No description provided for @logActionUsersDataSubjectRequestVerified.
  ///
  /// In en, this message translates to:
  /// **'Data request verified'**
  String get logActionUsersDataSubjectRequestVerified;

  /// No description provided for @logActionUsersDataSubjectRequestExecuted.
  ///
  /// In en, this message translates to:
  /// **'Data request executed'**
  String get logActionUsersDataSubjectRequestExecuted;

  /// No description provided for @logActionUsersLegalHoldPlaced.
  ///
  /// In en, this message translates to:
  /// **'Legal hold placed'**
  String get logActionUsersLegalHoldPlaced;

  /// No description provided for @logActionUsersLegalHoldReleased.
  ///
  /// In en, this message translates to:
  /// **'Legal hold released'**
  String get logActionUsersLegalHoldReleased;

  /// No description provided for @logActionUsersStaffAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Staff account created'**
  String get logActionUsersStaffAccountCreated;

  /// No description provided for @logActionUsersStaffAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'Staff account disabled'**
  String get logActionUsersStaffAccountDisabled;

  /// No description provided for @logActionUsersStaffAccountEnabled.
  ///
  /// In en, this message translates to:
  /// **'Staff account enabled'**
  String get logActionUsersStaffAccountEnabled;

  /// No description provided for @logActionUsersStaffAccountRoleChanged.
  ///
  /// In en, this message translates to:
  /// **'Staff role changed'**
  String get logActionUsersStaffAccountRoleChanged;

  /// No description provided for @logActionUsersStaffAccountSessionsRevoked.
  ///
  /// In en, this message translates to:
  /// **'Staff signed out everywhere'**
  String get logActionUsersStaffAccountSessionsRevoked;

  /// No description provided for @logActionUsersStaffAccountSetupLinkReissued.
  ///
  /// In en, this message translates to:
  /// **'New setup link issued'**
  String get logActionUsersStaffAccountSetupLinkReissued;

  /// No description provided for @logModuleAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get logModuleAnalytics;

  /// No description provided for @logModuleAppConfigs.
  ///
  /// In en, this message translates to:
  /// **'App configuration'**
  String get logModuleAppConfigs;

  /// No description provided for @logModuleAttendances.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get logModuleAttendances;

  /// No description provided for @logModuleAudits.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logModuleAudits;

  /// No description provided for @logModuleAuth.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get logModuleAuth;

  /// No description provided for @logModuleIncidents.
  ///
  /// In en, this message translates to:
  /// **'Incidents'**
  String get logModuleIncidents;

  /// No description provided for @logModuleLegalDocuments.
  ///
  /// In en, this message translates to:
  /// **'Legal documents'**
  String get logModuleLegalDocuments;

  /// No description provided for @logModuleMedia.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get logModuleMedia;

  /// No description provided for @logModuleNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get logModuleNotifications;

  /// No description provided for @logModulePlaces.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get logModulePlaces;

  /// No description provided for @logModuleReports.
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get logModuleReports;

  /// No description provided for @logModuleUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get logModuleUsers;

  /// No description provided for @logObjectAgeReview.
  ///
  /// In en, this message translates to:
  /// **'Age review'**
  String get logObjectAgeReview;

  /// No description provided for @logObjectAnalyticsKzUserCounts.
  ///
  /// In en, this message translates to:
  /// **'User counts'**
  String get logObjectAnalyticsKzUserCounts;

  /// No description provided for @logObjectAnalyticsMetrics.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get logObjectAnalyticsMetrics;

  /// No description provided for @logObjectAppParameter.
  ///
  /// In en, this message translates to:
  /// **'Server parameter'**
  String get logObjectAppParameter;

  /// No description provided for @logObjectAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get logObjectAppVersion;

  /// No description provided for @logObjectAttendanceRecord.
  ///
  /// In en, this message translates to:
  /// **'Attendance record'**
  String get logObjectAttendanceRecord;

  /// No description provided for @logObjectAuditAccessLog.
  ///
  /// In en, this message translates to:
  /// **'Access log'**
  String get logObjectAuditAccessLog;

  /// No description provided for @logObjectAuditEntry.
  ///
  /// In en, this message translates to:
  /// **'Log entry'**
  String get logObjectAuditEntry;

  /// No description provided for @logObjectCalendarDay.
  ///
  /// In en, this message translates to:
  /// **'Calendar day'**
  String get logObjectCalendarDay;

  /// No description provided for @logObjectEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get logObjectEvent;

  /// No description provided for @logObjectIncident.
  ///
  /// In en, this message translates to:
  /// **'Incident'**
  String get logObjectIncident;

  /// No description provided for @logObjectLegalDocumentVersion.
  ///
  /// In en, this message translates to:
  /// **'Legal document version'**
  String get logObjectLegalDocumentVersion;

  /// No description provided for @logObjectMaintenanceWindow.
  ///
  /// In en, this message translates to:
  /// **'Maintenance window'**
  String get logObjectMaintenanceWindow;

  /// No description provided for @logObjectMedia.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get logObjectMedia;

  /// No description provided for @logObjectModerationAction.
  ///
  /// In en, this message translates to:
  /// **'Moderation action'**
  String get logObjectModerationAction;

  /// No description provided for @logObjectPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get logObjectPlace;

  /// No description provided for @logObjectReportCase.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get logObjectReportCase;

  /// No description provided for @logObjectReportCaseGroup.
  ///
  /// In en, this message translates to:
  /// **'Case group'**
  String get logObjectReportCaseGroup;

  /// No description provided for @logObjectStaffAccount.
  ///
  /// In en, this message translates to:
  /// **'Staff account'**
  String get logObjectStaffAccount;

  /// No description provided for @logObjectStaffAlert.
  ///
  /// In en, this message translates to:
  /// **'Staff alert'**
  String get logObjectStaffAlert;

  /// No description provided for @logObjectStaffPushToken.
  ///
  /// In en, this message translates to:
  /// **'Browser push'**
  String get logObjectStaffPushToken;

  /// No description provided for @logObjectStaffSession.
  ///
  /// In en, this message translates to:
  /// **'Staff session'**
  String get logObjectStaffSession;

  /// No description provided for @logObjectStopWord.
  ///
  /// In en, this message translates to:
  /// **'Stop word'**
  String get logObjectStopWord;

  /// No description provided for @logObjectUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get logObjectUser;

  /// No description provided for @logOpenObject.
  ///
  /// In en, this message translates to:
  /// **'Open object'**
  String get logOpenObject;

  /// No description provided for @logOpenCase.
  ///
  /// In en, this message translates to:
  /// **'Open case'**
  String get logOpenCase;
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
