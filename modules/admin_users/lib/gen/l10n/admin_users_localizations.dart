// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_users_localizations_en.dart';
import 'admin_users_localizations_kk.dart';
import 'admin_users_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminUsersLocalizations
/// returned by `AdminUsersLocalizations.of(context)`.
///
/// Applications need to include `AdminUsersLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_users_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminUsersLocalizations.localizationsDelegates,
///   supportedLocales: AdminUsersLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AdminUsersLocalizations.supportedLocales
/// property.
abstract class AdminUsersLocalizations {
  AdminUsersLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminUsersLocalizations of(BuildContext context) {
    return Localizations.of<AdminUsersLocalizations>(
      context,
      AdminUsersLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminUsersLocalizations> delegate =
      _AdminUsersLocalizationsDelegate();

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

  /// No description provided for @usersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get usersTitle;

  /// No description provided for @usersScreensLabel.
  ///
  /// In en, this message translates to:
  /// **'Users section screens'**
  String get usersScreensLabel;

  /// No description provided for @usersRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get usersRefresh;

  /// No description provided for @usersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Phone, display name, user ID or event ID'**
  String get usersSearchHint;

  /// No description provided for @usersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get usersSearch;

  /// No description provided for @usersSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'A search by phone is recorded in the access log with the masked number.'**
  String get usersSearchHelp;

  /// No description provided for @usersSearchByLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by'**
  String get usersSearchByLabel;

  /// No description provided for @usersSearchByAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get usersSearchByAuto;

  /// No description provided for @usersSearchByPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get usersSearchByPhone;

  /// No description provided for @usersSearchByDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get usersSearchByDisplayName;

  /// No description provided for @usersSearchByUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get usersSearchByUserId;

  /// No description provided for @usersSearchByEventId.
  ///
  /// In en, this message translates to:
  /// **'Event ID'**
  String get usersSearchByEventId;

  /// No description provided for @usersFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get usersFilters;

  /// No description provided for @usersFiltersWithCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String usersFiltersWithCount(int count);

  /// No description provided for @usersFiltersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow the list of users'**
  String get usersFiltersSubtitle;

  /// No description provided for @usersFiltersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get usersFiltersReset;

  /// No description provided for @usersFiltersApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get usersFiltersApply;

  /// No description provided for @usersFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'User status'**
  String get usersFilterStatus;

  /// No description provided for @usersFilterStatusAll.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get usersFilterStatusAll;

  /// No description provided for @usersFilterStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get usersFilterStatusActive;

  /// No description provided for @usersFilterStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get usersFilterStatusBlocked;

  /// No description provided for @usersColumnName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get usersColumnName;

  /// No description provided for @usersColumnPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get usersColumnPhone;

  /// No description provided for @usersColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get usersColumnStatus;

  /// No description provided for @usersColumnRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get usersColumnRegistered;

  /// No description provided for @usersErasedName.
  ///
  /// In en, this message translates to:
  /// **'Erased account'**
  String get usersErasedName;

  /// No description provided for @usersNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone'**
  String get usersNoPhone;

  /// No description provided for @usersPhoneMasked.
  ///
  /// In en, this message translates to:
  /// **'•••• {last4}'**
  String usersPhoneMasked(String last4);

  /// No description provided for @usersStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get usersStatusActive;

  /// No description provided for @usersStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get usersStatusSuspended;

  /// No description provided for @usersStatusBanned.
  ///
  /// In en, this message translates to:
  /// **'Banned'**
  String get usersStatusBanned;

  /// No description provided for @usersStatusDeletionRequested.
  ///
  /// In en, this message translates to:
  /// **'Deletion requested'**
  String get usersStatusDeletionRequested;

  /// No description provided for @usersStatusDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get usersStatusDeleted;

  /// No description provided for @usersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get usersEmptyTitle;

  /// No description provided for @usersEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'There are no accounts yet.'**
  String get usersEmptyDescription;

  /// No description provided for @usersEmptyFilteredDescription.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this search or filter. Check the text and the search type.'**
  String get usersEmptyFilteredDescription;

  /// No description provided for @usersErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The users could not be loaded'**
  String get usersErrorTitle;

  /// No description provided for @usersErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get usersErrorDescription;

  /// No description provided for @usersOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get usersOfflineTitle;

  /// No description provided for @usersOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get usersOfflineDescription;

  /// No description provided for @usersSearchRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'This search cannot be run'**
  String get usersSearchRefusedTitle;

  /// No description provided for @usersErrorSearchInvalid.
  ///
  /// In en, this message translates to:
  /// **'The search text does not fit the search type: a phone is written with the country code (+7…), an ID is a UUID, and the text is up to 100 characters.'**
  String get usersErrorSearchInvalid;

  /// No description provided for @usersRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get usersRetry;

  /// No description provided for @usersOpenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The profile is not available yet.'**
  String get usersOpenUnavailable;

  /// No description provided for @usersPagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String usersPagination(int page, int total);

  /// No description provided for @profileBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get profileBack;

  /// No description provided for @profileRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get profileRefresh;

  /// No description provided for @profileApplyAction.
  ///
  /// In en, this message translates to:
  /// **'Apply action'**
  String get profileApplyAction;

  /// No description provided for @profileApplyActionSemantics.
  ///
  /// In en, this message translates to:
  /// **'Apply a moderation action to this user'**
  String get profileApplyActionSemantics;

  /// No description provided for @profileReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why do you open this profile?'**
  String get profileReasonTitle;

  /// No description provided for @profileReasonDescription.
  ///
  /// In en, this message translates to:
  /// **'The reason is written to the access log with your name and the time.'**
  String get profileReasonDescription;

  /// No description provided for @profileReasonCaseReview.
  ///
  /// In en, this message translates to:
  /// **'Case review'**
  String get profileReasonCaseReview;

  /// No description provided for @profileReasonDataSubjectRequest.
  ///
  /// In en, this message translates to:
  /// **'Data-subject request'**
  String get profileReasonDataSubjectRequest;

  /// No description provided for @profileReasonAuthorityRequest.
  ///
  /// In en, this message translates to:
  /// **'Authority request'**
  String get profileReasonAuthorityRequest;

  /// No description provided for @profileReasonUserSupport.
  ///
  /// In en, this message translates to:
  /// **'User support'**
  String get profileReasonUserSupport;

  /// No description provided for @profileReasonLegalHoldReview.
  ///
  /// In en, this message translates to:
  /// **'Legal hold review'**
  String get profileReasonLegalHoldReview;

  /// No description provided for @profileReasonOpen.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get profileReasonOpen;

  /// No description provided for @profileLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the profile'**
  String get profileLoading;

  /// No description provided for @profileNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get profileNotFoundTitle;

  /// No description provided for @profileNotFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'The account does not exist.'**
  String get profileNotFoundDescription;

  /// No description provided for @profileCaseLinkInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This case does not involve the user'**
  String get profileCaseLinkInvalidTitle;

  /// No description provided for @profileCaseLinkInvalidDescription.
  ///
  /// In en, this message translates to:
  /// **'Open the profile from a case of the reporter or the reported user.'**
  String get profileCaseLinkInvalidDescription;

  /// No description provided for @profileErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The profile could not be loaded'**
  String get profileErrorTitle;

  /// No description provided for @profileErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get profileErrorDescription;

  /// No description provided for @profileOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get profileOfflineTitle;

  /// No description provided for @profileOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get profileOfflineDescription;

  /// No description provided for @profileRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get profileRetry;

  /// No description provided for @profileLevelFull.
  ///
  /// In en, this message translates to:
  /// **'Your role sees the full phone and the consents.'**
  String get profileLevelFull;

  /// No description provided for @profileLevelCaseLinked.
  ///
  /// In en, this message translates to:
  /// **'Your role sees the masked phone and the consents of a user in your case.'**
  String get profileLevelCaseLinked;

  /// No description provided for @profileLevelBasic.
  ///
  /// In en, this message translates to:
  /// **'Your role sees the masked phone and no consents.'**
  String get profileLevelBasic;

  /// No description provided for @profileSectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get profileSectionDetails;

  /// No description provided for @profileFactStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get profileFactStatus;

  /// No description provided for @profileFactStatusUntil.
  ///
  /// In en, this message translates to:
  /// **'Status until'**
  String get profileFactStatusUntil;

  /// No description provided for @profileFactStatusReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get profileFactStatusReason;

  /// No description provided for @profileFactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profileFactPhone;

  /// No description provided for @profileFactPhoneState.
  ///
  /// In en, this message translates to:
  /// **'Phone confirmation'**
  String get profileFactPhoneState;

  /// No description provided for @profilePhoneConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get profilePhoneConfirmed;

  /// No description provided for @profilePhoneNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get profilePhoneNotConfirmed;

  /// No description provided for @profileFactSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign-in methods'**
  String get profileFactSignIn;

  /// No description provided for @profileSignInSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get profileSignInSms;

  /// No description provided for @profileSignInApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get profileSignInApple;

  /// No description provided for @profileSignInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get profileSignInGoogle;

  /// No description provided for @profileFactRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get profileFactRegistered;

  /// No description provided for @profileFactCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial badge'**
  String get profileFactCommercial;

  /// No description provided for @profileFactDeletionDue.
  ///
  /// In en, this message translates to:
  /// **'Erased on'**
  String get profileFactDeletionDue;

  /// No description provided for @profileYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get profileYes;

  /// No description provided for @profileNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get profileNo;

  /// No description provided for @profileSectionConsents.
  ///
  /// In en, this message translates to:
  /// **'Consents'**
  String get profileSectionConsents;

  /// No description provided for @profileConsentC1.
  ///
  /// In en, this message translates to:
  /// **'C1 · Personal data'**
  String get profileConsentC1;

  /// No description provided for @profileConsentC2.
  ///
  /// In en, this message translates to:
  /// **'C2 · Location'**
  String get profileConsentC2;

  /// No description provided for @profileConsentC5.
  ///
  /// In en, this message translates to:
  /// **'C5 · Marketing'**
  String get profileConsentC5;

  /// No description provided for @profileConsentGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get profileConsentGiven;

  /// No description provided for @profileConsentWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Not given (withdrawn)'**
  String get profileConsentWithdrawn;

  /// No description provided for @profileConsentLine.
  ///
  /// In en, this message translates to:
  /// **'{state} · {time}'**
  String profileConsentLine(String state, String time);

  /// No description provided for @profileConsentNotGiven.
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get profileConsentNotGiven;

  /// No description provided for @profileConsentEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier records'**
  String get profileConsentEarlier;

  /// No description provided for @profileConsentDocument.
  ///
  /// In en, this message translates to:
  /// **'{name} · version {version}'**
  String profileConsentDocument(String name, String version);

  /// No description provided for @profileDocumentTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get profileDocumentTermsOfService;

  /// No description provided for @profileDocumentPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get profileDocumentPrivacyPolicy;

  /// No description provided for @profileDocumentPersonalData.
  ///
  /// In en, this message translates to:
  /// **'Consent to personal data processing'**
  String get profileDocumentPersonalData;

  /// No description provided for @profileDocumentLocation.
  ///
  /// In en, this message translates to:
  /// **'Location consent'**
  String get profileDocumentLocation;

  /// No description provided for @profileDocumentMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing consent'**
  String get profileDocumentMarketing;

  /// No description provided for @profileDocumentCommunityRules.
  ///
  /// In en, this message translates to:
  /// **'Community rules'**
  String get profileDocumentCommunityRules;

  /// No description provided for @profileDocumentOrganizerTerms.
  ///
  /// In en, this message translates to:
  /// **'Organizer terms'**
  String get profileDocumentOrganizerTerms;

  /// No description provided for @profileDocumentModerationPolicy.
  ///
  /// In en, this message translates to:
  /// **'Moderation policy'**
  String get profileDocumentModerationPolicy;

  /// No description provided for @profileSectionHolds.
  ///
  /// In en, this message translates to:
  /// **'Legal holds'**
  String get profileSectionHolds;

  /// No description provided for @profileNoHolds.
  ///
  /// In en, this message translates to:
  /// **'No legal holds.'**
  String get profileNoHolds;

  /// No description provided for @profileHoldLine.
  ///
  /// In en, this message translates to:
  /// **'{reason} · placed {time} by {by}'**
  String profileHoldLine(String reason, String time, String by);

  /// No description provided for @profileHoldReleased.
  ///
  /// In en, this message translates to:
  /// **'Released {time}'**
  String profileHoldReleased(String time);

  /// No description provided for @profileHoldActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get profileHoldActive;

  /// No description provided for @profileSectionStats.
  ///
  /// In en, this message translates to:
  /// **'Reputation and reliability'**
  String get profileSectionStats;

  /// No description provided for @profileStatCreated.
  ///
  /// In en, this message translates to:
  /// **'Events created'**
  String get profileStatCreated;

  /// No description provided for @profileStatHeld.
  ///
  /// In en, this message translates to:
  /// **'Events held'**
  String get profileStatHeld;

  /// No description provided for @profileStatAttended.
  ///
  /// In en, this message translates to:
  /// **'Events attended'**
  String get profileStatAttended;

  /// No description provided for @profileStatCancellations.
  ///
  /// In en, this message translates to:
  /// **'Cancellations in 90 days'**
  String get profileStatCancellations;

  /// No description provided for @profileStatAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get profileStatAttendance;

  /// No description provided for @profileStatReliability.
  ///
  /// In en, this message translates to:
  /// **'Reliability'**
  String get profileStatReliability;

  /// No description provided for @profileStatNoData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data'**
  String get profileStatNoData;

  /// No description provided for @profileStatPercent.
  ///
  /// In en, this message translates to:
  /// **'{value} %'**
  String profileStatPercent(int value);

  /// No description provided for @profileStatReliabilityRestricted.
  ///
  /// In en, this message translates to:
  /// **'{value} %, restricted by reliability'**
  String profileStatReliabilityRestricted(int value);

  /// No description provided for @profileTabBlocks.
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get profileTabBlocks;

  /// No description provided for @profileTabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get profileTabReports;

  /// No description provided for @profileTabHistory.
  ///
  /// In en, this message translates to:
  /// **'Moderation history'**
  String get profileTabHistory;

  /// No description provided for @profileTabOrganized.
  ///
  /// In en, this message translates to:
  /// **'Events organized'**
  String get profileTabOrganized;

  /// No description provided for @profileTabJoined.
  ///
  /// In en, this message translates to:
  /// **'Events joined'**
  String get profileTabJoined;

  /// No description provided for @profileTabsLabel.
  ///
  /// In en, this message translates to:
  /// **'Lists of the profile'**
  String get profileTabsLabel;

  /// No description provided for @profileDirectionBy.
  ///
  /// In en, this message translates to:
  /// **'By this user'**
  String get profileDirectionBy;

  /// No description provided for @profileDirectionAgainst.
  ///
  /// In en, this message translates to:
  /// **'Against this user'**
  String get profileDirectionAgainst;

  /// No description provided for @profileColumnItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get profileColumnItem;

  /// No description provided for @profileColumnDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get profileColumnDetails;

  /// No description provided for @profileColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get profileColumnStatus;

  /// No description provided for @profileColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get profileColumnDate;

  /// No description provided for @profileTabEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get profileTabEmptyTitle;

  /// No description provided for @profileTabEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'This list has no rows for the user.'**
  String get profileTabEmptyDescription;

  /// No description provided for @profileTabErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'This list could not be loaded'**
  String get profileTabErrorTitle;

  /// No description provided for @profileTabErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get profileTabErrorDescription;

  /// No description provided for @profileTabForbiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Not available for your role'**
  String get profileTabForbiddenTitle;

  /// No description provided for @profileTabForbiddenDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask a colleague with a wider role.'**
  String get profileTabForbiddenDescription;

  /// No description provided for @profileValueReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get profileValueReceived;

  /// No description provided for @profileValueTriaged.
  ///
  /// In en, this message translates to:
  /// **'Triaged'**
  String get profileValueTriaged;

  /// No description provided for @profileValueDecided.
  ///
  /// In en, this message translates to:
  /// **'Decided'**
  String get profileValueDecided;

  /// No description provided for @profileValueAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get profileValueAnswered;

  /// No description provided for @profileValueAppealed.
  ///
  /// In en, this message translates to:
  /// **'Appealed'**
  String get profileValueAppealed;

  /// No description provided for @profileValueClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get profileValueClosed;

  /// No description provided for @profileValueActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get profileValueActive;

  /// No description provided for @profileValueScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get profileValueScheduled;

  /// No description provided for @profileValueEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get profileValueEnded;

  /// No description provided for @profileValueReverted.
  ///
  /// In en, this message translates to:
  /// **'Reverted'**
  String get profileValueReverted;

  /// No description provided for @profileValueDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get profileValueDraft;

  /// No description provided for @profileValueUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get profileValueUnderReview;

  /// No description provided for @profileValuePublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get profileValuePublished;

  /// No description provided for @profileValueHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get profileValueHidden;

  /// No description provided for @profileValueCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get profileValueCancelled;

  /// No description provided for @profileValueCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get profileValueCompleted;

  /// No description provided for @profileValueGoing.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get profileValueGoing;

  /// No description provided for @profileValuePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get profileValuePending;

  /// No description provided for @profileValueDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get profileValueDeclined;

  /// No description provided for @profileValueExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get profileValueExpired;

  /// No description provided for @profileValueLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get profileValueLeft;

  /// No description provided for @profileValueWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting list'**
  String get profileValueWaiting;

  /// No description provided for @profileValuePromoted.
  ///
  /// In en, this message translates to:
  /// **'Promoted'**
  String get profileValuePromoted;

  /// No description provided for @profileValueWarn.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get profileValueWarn;

  /// No description provided for @profileValueRestrict.
  ///
  /// In en, this message translates to:
  /// **'Restriction'**
  String get profileValueRestrict;

  /// No description provided for @profileValueSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get profileValueSuspend;

  /// No description provided for @profileValueBan.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get profileValueBan;

  /// No description provided for @profileValueRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get profileValueRestore;

  /// No description provided for @profileValueHideContent.
  ///
  /// In en, this message translates to:
  /// **'Content hidden'**
  String get profileValueHideContent;

  /// No description provided for @profileValueRemoveContent.
  ///
  /// In en, this message translates to:
  /// **'Content removed'**
  String get profileValueRemoveContent;

  /// No description provided for @profileValueHideProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo hidden'**
  String get profileValueHideProfilePhoto;

  /// No description provided for @profileValueUnpublishEvent.
  ///
  /// In en, this message translates to:
  /// **'Event unpublished'**
  String get profileValueUnpublishEvent;

  /// No description provided for @profileValueCancelEvent.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get profileValueCancelEvent;

  /// No description provided for @profileValueApproveEvent.
  ///
  /// In en, this message translates to:
  /// **'Event approved'**
  String get profileValueApproveEvent;

  /// No description provided for @profileValueDeclineEvent.
  ///
  /// In en, this message translates to:
  /// **'Event declined'**
  String get profileValueDeclineEvent;

  /// No description provided for @profileValueLiftAutomatedDecision.
  ///
  /// In en, this message translates to:
  /// **'Automated decision lifted'**
  String get profileValueLiftAutomatedDecision;

  /// No description provided for @dialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogCancel;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @reasonHelper.
  ///
  /// In en, this message translates to:
  /// **'{max} characters at most, at least 5. It is recorded with the action.'**
  String reasonHelper(int max);

  /// No description provided for @reasonError.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason of 5 to {max} characters.'**
  String reasonError(int max);

  /// No description provided for @failTitle.
  ///
  /// In en, this message translates to:
  /// **'The request did not go through'**
  String get failTitle;

  /// No description provided for @failForbidden.
  ///
  /// In en, this message translates to:
  /// **'This is not available for your role.'**
  String get failForbidden;

  /// No description provided for @failOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check the network and try again.'**
  String get failOffline;

  /// No description provided for @failValidation.
  ///
  /// In en, this message translates to:
  /// **'Check the entered values and try again.'**
  String get failValidation;

  /// No description provided for @failUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'This user was not found.'**
  String get failUserNotFound;

  /// No description provided for @failGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get failGeneric;

  /// No description provided for @failDsrPhoneMissing.
  ///
  /// In en, this message translates to:
  /// **'This account has no registered phone, so a code cannot be sent. The person uses the export or deletion in the app instead.'**
  String get failDsrPhoneMissing;

  /// No description provided for @failDsrAlreadyOpen.
  ///
  /// In en, this message translates to:
  /// **'A request for this person is already open. Finish or wait for it first.'**
  String get failDsrAlreadyOpen;

  /// No description provided for @failOtpDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'The code could not be sent. Try again in a moment.'**
  String get failOtpDeliveryFailed;

  /// No description provided for @failOtpCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong. After five wrong codes the request is rejected.'**
  String get failOtpCodeInvalid;

  /// No description provided for @failDsrVerificationExpired.
  ///
  /// In en, this message translates to:
  /// **'The code expired or the request was rejected. It can never be executed; register a new one.'**
  String get failDsrVerificationExpired;

  /// No description provided for @failDsrInvalidState.
  ///
  /// In en, this message translates to:
  /// **'The request is in another state now. The list was reloaded.'**
  String get failDsrInvalidState;

  /// No description provided for @failDsrNotFound.
  ///
  /// In en, this message translates to:
  /// **'The request was not found.'**
  String get failDsrNotFound;

  /// No description provided for @failDsrNotVerified.
  ///
  /// In en, this message translates to:
  /// **'The request is not verified yet. Enter the code first.'**
  String get failDsrNotVerified;

  /// No description provided for @failDeletionAlreadyRequested.
  ///
  /// In en, this message translates to:
  /// **'A deletion of this account is already running.'**
  String get failDeletionAlreadyRequested;

  /// No description provided for @profileDataRequests.
  ///
  /// In en, this message translates to:
  /// **'Data requests'**
  String get profileDataRequests;

  /// No description provided for @dsrTitle.
  ///
  /// In en, this message translates to:
  /// **'Data-subject requests'**
  String get dsrTitle;

  /// No description provided for @dsrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export and deletion requests received outside the app'**
  String get dsrSubtitle;

  /// No description provided for @dsrCreate.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get dsrCreate;

  /// No description provided for @dsrCreateSemantics.
  ///
  /// In en, this message translates to:
  /// **'Register a data-subject request'**
  String get dsrCreateSemantics;

  /// No description provided for @dsrColumnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get dsrColumnType;

  /// No description provided for @dsrColumnState.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get dsrColumnState;

  /// No description provided for @dsrColumnReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get dsrColumnReceived;

  /// No description provided for @dsrColumnDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dsrColumnDue;

  /// No description provided for @dsrColumnJob.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get dsrColumnJob;

  /// No description provided for @dsrColumnActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get dsrColumnActions;

  /// No description provided for @dsrNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get dsrNoDueDate;

  /// No description provided for @dsrEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests'**
  String get dsrEmptyTitle;

  /// No description provided for @dsrEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'No data-subject request was registered for this person.'**
  String get dsrEmptyDescription;

  /// No description provided for @dsrKeptNote.
  ///
  /// In en, this message translates to:
  /// **'Data tied to an open complaint or a legal hold is kept with restricted access when a deletion runs; see the deletions list.'**
  String get dsrKeptNote;

  /// No description provided for @dsrKindExport.
  ///
  /// In en, this message translates to:
  /// **'Data export'**
  String get dsrKindExport;

  /// No description provided for @dsrKindDeletion.
  ///
  /// In en, this message translates to:
  /// **'Account deletion'**
  String get dsrKindDeletion;

  /// No description provided for @dsrKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Request type'**
  String get dsrKindLabel;

  /// No description provided for @dsrChannelLabel.
  ///
  /// In en, this message translates to:
  /// **'Received by'**
  String get dsrChannelLabel;

  /// No description provided for @dsrChannelEmail.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get dsrChannelEmail;

  /// No description provided for @dsrChannelLetter.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get dsrChannelLetter;

  /// No description provided for @dsrChannelPhoneCall.
  ///
  /// In en, this message translates to:
  /// **'Phone call'**
  String get dsrChannelPhoneCall;

  /// No description provided for @dsrChannelOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dsrChannelOther;

  /// No description provided for @dsrNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get dsrNoteLabel;

  /// No description provided for @dsrStatusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for code'**
  String get dsrStatusAwaiting;

  /// No description provided for @dsrStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get dsrStatusVerified;

  /// No description provided for @dsrStatusExecuted.
  ///
  /// In en, this message translates to:
  /// **'Executed'**
  String get dsrStatusExecuted;

  /// No description provided for @dsrStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get dsrStatusRejected;

  /// No description provided for @dsrJobAwaiting.
  ///
  /// In en, this message translates to:
  /// **'A code was sent to the registered phone; it works for 30 minutes.'**
  String get dsrJobAwaiting;

  /// No description provided for @dsrJobVerified.
  ///
  /// In en, this message translates to:
  /// **'Ready to run'**
  String get dsrJobVerified;

  /// No description provided for @dsrJobRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected: it can never be executed.'**
  String get dsrJobRejected;

  /// No description provided for @dsrJobExportStarted.
  ///
  /// In en, this message translates to:
  /// **'Export started, due {date}. The JSON file is delivered in the app.'**
  String dsrJobExportStarted(String date);

  /// No description provided for @dsrJobDeletionStarted.
  ///
  /// In en, this message translates to:
  /// **'Sign-in blocked, erasure due {date}. Data tied to a complaint or legal hold is kept.'**
  String dsrJobDeletionStarted(String date);

  /// No description provided for @dsrCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Register a data-subject request'**
  String get dsrCreateTitle;

  /// No description provided for @dsrCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'A code is sent to the phone registered on the account. The person reads it back to you.'**
  String get dsrCreateDescription;

  /// No description provided for @dsrCreateSubmit.
  ///
  /// In en, this message translates to:
  /// **'Register and send code'**
  String get dsrCreateSubmit;

  /// No description provided for @dsrCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent to the registered phone'**
  String get dsrCodeSent;

  /// No description provided for @dsrEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get dsrEnterCode;

  /// No description provided for @dsrVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get dsrVerifyTitle;

  /// No description provided for @dsrVerifyDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask the person for the six-digit code. After five wrong codes or 30 minutes the request is rejected for good.'**
  String get dsrVerifyDescription;

  /// No description provided for @dsrVerifySubmit.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get dsrVerifySubmit;

  /// No description provided for @dsrCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get dsrCodeLabel;

  /// No description provided for @dsrCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'Six digits'**
  String get dsrCodeHelper;

  /// No description provided for @dsrCodeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Six-digit verification code the person read back'**
  String get dsrCodeSemantics;

  /// No description provided for @dsrVerified.
  ///
  /// In en, this message translates to:
  /// **'The request is verified'**
  String get dsrVerified;

  /// No description provided for @dsrExecuteExport.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get dsrExecuteExport;

  /// No description provided for @dsrExecuteDeletion.
  ///
  /// In en, this message translates to:
  /// **'Execute deletion'**
  String get dsrExecuteDeletion;

  /// No description provided for @dsrExecuteExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export the data?'**
  String get dsrExecuteExportTitle;

  /// No description provided for @dsrExecuteExportDescription.
  ///
  /// In en, this message translates to:
  /// **'A machine-readable JSON file is prepared and delivered to the person in the app within 10 working days.'**
  String get dsrExecuteExportDescription;

  /// No description provided for @dsrExecuteDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Execute the deletion?'**
  String get dsrExecuteDeletionTitle;

  /// No description provided for @dsrExecuteDeletionDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is blocked at once and the erasure completes within 15 working days. Data tied to an open complaint or a legal hold is kept with restricted access. This cannot be undone.'**
  String get dsrExecuteDeletionDescription;

  /// No description provided for @dsrExportStarted.
  ///
  /// In en, this message translates to:
  /// **'Export started'**
  String get dsrExportStarted;

  /// No description provided for @dsrDeletionStarted.
  ///
  /// In en, this message translates to:
  /// **'Deletion started: sign-in is blocked'**
  String get dsrDeletionStarted;

  /// No description provided for @failLegalHoldNotFound.
  ///
  /// In en, this message translates to:
  /// **'This legal hold was not found.'**
  String get failLegalHoldNotFound;

  /// No description provided for @failLegalHoldAlreadyReleased.
  ///
  /// In en, this message translates to:
  /// **'This legal hold was already released.'**
  String get failLegalHoldAlreadyReleased;

  /// No description provided for @profileHoldPlace.
  ///
  /// In en, this message translates to:
  /// **'Place legal hold'**
  String get profileHoldPlace;

  /// No description provided for @profileHoldRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get profileHoldRelease;

  /// No description provided for @profileHoldReleaseSemantics.
  ///
  /// In en, this message translates to:
  /// **'Release the legal hold: {reason}'**
  String profileHoldReleaseSemantics(String reason);

  /// No description provided for @profileHoldPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Place a legal hold'**
  String get profileHoldPlaceTitle;

  /// No description provided for @profileHoldPlaceDescription.
  ///
  /// In en, this message translates to:
  /// **'The data stays out of erasure while a complaint or an authority matter is open. A running deletion shows as partially held.'**
  String get profileHoldPlaceDescription;

  /// No description provided for @profileHoldPlaceSubmit.
  ///
  /// In en, this message translates to:
  /// **'Place hold'**
  String get profileHoldPlaceSubmit;

  /// No description provided for @profileHoldPlaced.
  ///
  /// In en, this message translates to:
  /// **'The legal hold was placed'**
  String get profileHoldPlaced;

  /// No description provided for @profileHoldReleaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Release the legal hold'**
  String get profileHoldReleaseTitle;

  /// No description provided for @profileHoldReleaseDescription.
  ///
  /// In en, this message translates to:
  /// **'The hold \"{reason}\" ends. A deletion that was partially held resumes erasure of this scope on its next run.'**
  String profileHoldReleaseDescription(String reason);

  /// No description provided for @profileHoldReleaseSubmit.
  ///
  /// In en, this message translates to:
  /// **'Release hold'**
  String get profileHoldReleaseSubmit;

  /// No description provided for @profileHoldReleasedSnack.
  ///
  /// In en, this message translates to:
  /// **'The legal hold was released'**
  String get profileHoldReleasedSnack;

  /// No description provided for @usersLinkDeletions.
  ///
  /// In en, this message translates to:
  /// **'Deletions'**
  String get usersLinkDeletions;

  /// No description provided for @deletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Deletions'**
  String get deletionTitle;

  /// No description provided for @deletionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every deletion job against its 15-working-day deadline'**
  String get deletionSubtitle;

  /// No description provided for @deletionEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No deletions'**
  String get deletionEmptyTitle;

  /// No description provided for @deletionEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'No deletion job exists.'**
  String get deletionEmptyDescription;

  /// No description provided for @deletionColumnUser.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get deletionColumnUser;

  /// No description provided for @deletionColumnStarted.
  ///
  /// In en, this message translates to:
  /// **'Started by'**
  String get deletionColumnStarted;

  /// No description provided for @deletionColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get deletionColumnStatus;

  /// No description provided for @deletionColumnDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get deletionColumnDue;

  /// No description provided for @deletionColumnHeld.
  ///
  /// In en, this message translates to:
  /// **'Held scopes'**
  String get deletionColumnHeld;

  /// No description provided for @deletionUserRef.
  ///
  /// In en, this message translates to:
  /// **'…{id}'**
  String deletionUserRef(String id);

  /// No description provided for @deletionDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get deletionDueSoon;

  /// No description provided for @deletionNothingHeld.
  ///
  /// In en, this message translates to:
  /// **'Nothing held'**
  String get deletionNothingHeld;

  /// No description provided for @deletionStatusRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get deletionStatusRequested;

  /// No description provided for @deletionStatusSignInBlocked.
  ///
  /// In en, this message translates to:
  /// **'Sign-in blocked'**
  String get deletionStatusSignInBlocked;

  /// No description provided for @deletionStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get deletionStatusCompleted;

  /// No description provided for @deletionStatusPartiallyHeld.
  ///
  /// In en, this message translates to:
  /// **'Partially held'**
  String get deletionStatusPartiallyHeld;

  /// No description provided for @deletionSourceUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get deletionSourceUser;

  /// No description provided for @deletionSourceStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get deletionSourceStaff;

  /// No description provided for @deletionReasonUserRequest.
  ///
  /// In en, this message translates to:
  /// **'User request'**
  String get deletionReasonUserRequest;

  /// No description provided for @deletionReasonConsentWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Consent withdrawn'**
  String get deletionReasonConsentWithdrawn;

  /// No description provided for @deletionReasonDataSubjectRequest.
  ///
  /// In en, this message translates to:
  /// **'Data-subject request'**
  String get deletionReasonDataSubjectRequest;

  /// No description provided for @deletionReasonUnderAge.
  ///
  /// In en, this message translates to:
  /// **'Under age'**
  String get deletionReasonUnderAge;

  /// No description provided for @profileSectionCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial badge'**
  String get profileSectionCommercial;

  /// No description provided for @profileCommercialNotSet.
  ///
  /// In en, this message translates to:
  /// **'The badge is not set.'**
  String get profileCommercialNotSet;

  /// No description provided for @profileCommercialSetByUser.
  ///
  /// In en, this message translates to:
  /// **'The badge is set by the user.'**
  String get profileCommercialSetByUser;

  /// No description provided for @profileCommercialSetByModerator.
  ///
  /// In en, this message translates to:
  /// **'The badge is set by a moderator.'**
  String get profileCommercialSetByModerator;

  /// No description provided for @profileCommercialHelp.
  ///
  /// In en, this message translates to:
  /// **'The user cannot turn off a badge set by a moderator. To warn the user instead, apply an action through a case.'**
  String get profileCommercialHelp;

  /// No description provided for @profileCommercialSet.
  ///
  /// In en, this message translates to:
  /// **'Set badge'**
  String get profileCommercialSet;

  /// No description provided for @profileCommercialClear.
  ///
  /// In en, this message translates to:
  /// **'Clear badge'**
  String get profileCommercialClear;

  /// No description provided for @profileCommercialSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the Commercial badge'**
  String get profileCommercialSetTitle;

  /// No description provided for @profileCommercialSetDescription.
  ///
  /// In en, this message translates to:
  /// **'Use it for a user who charges outside the app. The change is recorded with your reason.'**
  String get profileCommercialSetDescription;

  /// No description provided for @profileCommercialClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the Commercial badge'**
  String get profileCommercialClearTitle;

  /// No description provided for @profileCommercialClearDescription.
  ///
  /// In en, this message translates to:
  /// **'The badge is removed from the profile. The change is recorded with your reason.'**
  String get profileCommercialClearDescription;

  /// No description provided for @profileCommercialWasSet.
  ///
  /// In en, this message translates to:
  /// **'The badge was set'**
  String get profileCommercialWasSet;

  /// No description provided for @profileCommercialWasCleared.
  ///
  /// In en, this message translates to:
  /// **'The badge was cleared'**
  String get profileCommercialWasCleared;

  /// No description provided for @failStaffEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this e-mail already exists.'**
  String get failStaffEmailTaken;

  /// No description provided for @failStaffEmergencyRole.
  ///
  /// In en, this message translates to:
  /// **'The emergency admin account must have the super admin role.'**
  String get failStaffEmergencyRole;

  /// No description provided for @failStaffSelfChange.
  ///
  /// In en, this message translates to:
  /// **'You cannot change your own role or disable your own account.'**
  String get failStaffSelfChange;

  /// No description provided for @failStaffLastSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'The last active super admin cannot be demoted or disabled.'**
  String get failStaffLastSuperAdmin;

  /// No description provided for @failStaffNotFound.
  ///
  /// In en, this message translates to:
  /// **'This staff account was not found.'**
  String get failStaffNotFound;

  /// No description provided for @usersLinkStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts'**
  String get usersLinkStaff;

  /// No description provided for @staffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts'**
  String get staffTitle;

  /// No description provided for @staffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who has access to the admin, with which role'**
  String get staffSubtitle;

  /// No description provided for @staffEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No staff accounts'**
  String get staffEmptyTitle;

  /// No description provided for @staffEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Create the first staff account.'**
  String get staffEmptyDescription;

  /// No description provided for @staffCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get staffCreate;

  /// No description provided for @staffColumnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get staffColumnName;

  /// No description provided for @staffColumnEmail.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get staffColumnEmail;

  /// No description provided for @staffColumnRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get staffColumnRole;

  /// No description provided for @staffColumnState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get staffColumnState;

  /// No description provided for @staffColumnLastSignIn.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in'**
  String get staffColumnLastSignIn;

  /// No description provided for @staffColumnActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get staffColumnActions;

  /// No description provided for @staffNeverSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get staffNeverSignedIn;

  /// No description provided for @staffEmergencyMarker.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get staffEmergencyMarker;

  /// No description provided for @staffRoleSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get staffRoleSuperAdmin;

  /// No description provided for @staffRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get staffRoleAdmin;

  /// No description provided for @staffRoleModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get staffRoleModerator;

  /// No description provided for @staffRoleSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get staffRoleSupport;

  /// No description provided for @staffStateInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get staffStateInvited;

  /// No description provided for @staffStateActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get staffStateActive;

  /// No description provided for @staffStateLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get staffStateLocked;

  /// No description provided for @staffStateDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get staffStateDisabled;

  /// No description provided for @staffActionSemantics.
  ///
  /// In en, this message translates to:
  /// **'{action}: {name}'**
  String staffActionSemantics(String action, String name);

  /// No description provided for @staffDisableAction.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get staffDisableAction;

  /// No description provided for @staffEnableAction.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get staffEnableAction;

  /// No description provided for @staffCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a staff account'**
  String get staffCreateTitle;

  /// No description provided for @staffCreateDescription.
  ///
  /// In en, this message translates to:
  /// **'The new member gets a one-time link to set a password. It is shown once, after you create the account.'**
  String get staffCreateDescription;

  /// No description provided for @staffCreateSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get staffCreateSubmit;

  /// No description provided for @staffEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get staffEmailLabel;

  /// No description provided for @staffEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address, for example name@example.com'**
  String get staffEmailInvalid;

  /// No description provided for @staffNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 2 to 40 characters'**
  String get staffNameInvalid;

  /// No description provided for @staffNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get staffNameLabel;

  /// No description provided for @staffNameHelper.
  ///
  /// In en, this message translates to:
  /// **'2 to 40 characters'**
  String get staffNameHelper;

  /// No description provided for @staffRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get staffRoleLabel;

  /// No description provided for @staffEmergencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency admin account'**
  String get staffEmergencyLabel;

  /// No description provided for @staffEmergencyDescription.
  ///
  /// In en, this message translates to:
  /// **'Only with the super admin role.'**
  String get staffEmergencyDescription;

  /// No description provided for @staffNewRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'New role'**
  String get staffNewRoleLabel;

  /// No description provided for @staffRoleChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the role'**
  String get staffRoleChangeTitle;

  /// No description provided for @staffRoleChangeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the new role of {name}. The change is recorded with your reason.'**
  String staffRoleChangeDescription(String name);

  /// No description provided for @staffRoleChangeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get staffRoleChangeSubmit;

  /// No description provided for @staffRoleChanged.
  ///
  /// In en, this message translates to:
  /// **'The role was changed'**
  String get staffRoleChanged;

  /// No description provided for @staffDisableTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable the account'**
  String get staffDisableTitle;

  /// No description provided for @staffDisableDescription.
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer sign in and every session is ended.'**
  String staffDisableDescription(String name);

  /// No description provided for @staffDisableSubmit.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get staffDisableSubmit;

  /// No description provided for @staffDisabled.
  ///
  /// In en, this message translates to:
  /// **'The account was disabled'**
  String get staffDisabled;

  /// No description provided for @staffEnableTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable the account'**
  String get staffEnableTitle;

  /// No description provided for @staffEnableDescription.
  ///
  /// In en, this message translates to:
  /// **'{name} can sign in again with the current password.'**
  String staffEnableDescription(String name);

  /// No description provided for @staffEnableSubmit.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get staffEnableSubmit;

  /// No description provided for @staffEnabled.
  ///
  /// In en, this message translates to:
  /// **'The account was enabled'**
  String get staffEnabled;

  /// No description provided for @staffRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere'**
  String get staffRevokeTitle;

  /// No description provided for @staffRevokeDescription.
  ///
  /// In en, this message translates to:
  /// **'Every session of {name} ends at once.'**
  String staffRevokeDescription(String name);

  /// No description provided for @staffRevokeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get staffRevokeSubmit;

  /// No description provided for @staffRevoked.
  ///
  /// In en, this message translates to:
  /// **'The member was signed out everywhere'**
  String get staffRevoked;

  /// No description provided for @staffReissueTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue a new setup link'**
  String get staffReissueTitle;

  /// No description provided for @staffReissueDescription.
  ///
  /// In en, this message translates to:
  /// **'For a forgotten password. The password of {name} stops working at once, earlier links are voided and every session ends. The new link is shown once.'**
  String staffReissueDescription(String name);

  /// No description provided for @staffReissueSubmit.
  ///
  /// In en, this message translates to:
  /// **'Issue link'**
  String get staffReissueSubmit;

  /// No description provided for @staffReissued.
  ///
  /// In en, this message translates to:
  /// **'A new setup link was issued'**
  String get staffReissued;

  /// No description provided for @staffLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup link'**
  String get staffLinkTitle;

  /// No description provided for @staffLinkDescription.
  ///
  /// In en, this message translates to:
  /// **'Hand this link to {name} privately. It works once and expires on {expires}.'**
  String staffLinkDescription(String name, String expires);

  /// No description provided for @staffLinkSemantics.
  ///
  /// In en, this message translates to:
  /// **'One-time setup link'**
  String get staffLinkSemantics;

  /// No description provided for @staffLinkCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get staffLinkCopy;

  /// No description provided for @staffLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get staffLinkCopied;

  /// No description provided for @staffLinkDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get staffLinkDone;

  /// No description provided for @staffLinkOnceTitle.
  ///
  /// In en, this message translates to:
  /// **'Shown once'**
  String get staffLinkOnceTitle;

  /// No description provided for @staffLinkOnceMessage.
  ///
  /// In en, this message translates to:
  /// **'Once you close this window the link cannot be shown again. A new one can be issued.'**
  String get staffLinkOnceMessage;

  /// No description provided for @userDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'User {id}'**
  String userDocumentTitle(String id);
}

class _AdminUsersLocalizationsDelegate
    extends LocalizationsDelegate<AdminUsersLocalizations> {
  const _AdminUsersLocalizationsDelegate();

  @override
  Future<AdminUsersLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminUsersLocalizations>(
      lookupAdminUsersLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminUsersLocalizationsDelegate old) => false;
}

AdminUsersLocalizations lookupAdminUsersLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminUsersLocalizationsEn();
    case 'kk':
      return AdminUsersLocalizationsKk();
    case 'ru':
      return AdminUsersLocalizationsRu();
  }

  throw FlutterError(
    'AdminUsersLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
