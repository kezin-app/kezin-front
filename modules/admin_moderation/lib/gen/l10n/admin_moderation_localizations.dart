// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_moderation_localizations_en.dart';
import 'admin_moderation_localizations_kk.dart';
import 'admin_moderation_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminModerationLocalizations
/// returned by `AdminModerationLocalizations.of(context)`.
///
/// Applications need to include `AdminModerationLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_moderation_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminModerationLocalizations.localizationsDelegates,
///   supportedLocales: AdminModerationLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AdminModerationLocalizations.supportedLocales
/// property.
abstract class AdminModerationLocalizations {
  AdminModerationLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminModerationLocalizations of(BuildContext context) {
    return Localizations.of<AdminModerationLocalizations>(
      context,
      AdminModerationLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminModerationLocalizations> delegate =
      _AdminModerationLocalizationsDelegate();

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

  /// No description provided for @queueTitle.
  ///
  /// In en, this message translates to:
  /// **'Moderation queue'**
  String get queueTitle;

  /// No description provided for @queueTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Moderation queue'**
  String get queueTableLabel;

  /// No description provided for @queueRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get queueRefresh;

  /// No description provided for @queueFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get queueFilters;

  /// No description provided for @queueFiltersWithCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String queueFiltersWithCount(int count);

  /// No description provided for @queueFiltersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow the queue'**
  String get queueFiltersSubtitle;

  /// No description provided for @queueFiltersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get queueFiltersReset;

  /// No description provided for @queueFiltersApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get queueFiltersApply;

  /// No description provided for @queueFiltersClose.
  ///
  /// In en, this message translates to:
  /// **'Close filters'**
  String get queueFiltersClose;

  /// No description provided for @queueFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get queueFilterAll;

  /// No description provided for @queueFilterItemKind.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get queueFilterItemKind;

  /// No description provided for @queueFilterCaseKind.
  ///
  /// In en, this message translates to:
  /// **'Case kind'**
  String get queueFilterCaseKind;

  /// No description provided for @queueFilterSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get queueFilterSeverity;

  /// No description provided for @queueFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get queueFilterStatus;

  /// No description provided for @queueFilterAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get queueFilterAssignee;

  /// No description provided for @queueFilterAssigneeAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get queueFilterAssigneeAnyone;

  /// No description provided for @queueFilterAssigneeMe.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get queueFilterAssigneeMe;

  /// No description provided for @queueFilterAssigneeUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get queueFilterAssigneeUnassigned;

  /// No description provided for @queueFilterOverdueOnly.
  ///
  /// In en, this message translates to:
  /// **'Overdue only'**
  String get queueFilterOverdueOnly;

  /// No description provided for @queueColumnCase.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get queueColumnCase;

  /// No description provided for @queueColumnKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get queueColumnKind;

  /// No description provided for @queueColumnTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get queueColumnTarget;

  /// No description provided for @queueColumnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get queueColumnCategory;

  /// No description provided for @queueColumnSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get queueColumnSeverity;

  /// No description provided for @queueColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get queueColumnStatus;

  /// No description provided for @queueColumnReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get queueColumnReports;

  /// No description provided for @queueColumnAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get queueColumnAssignee;

  /// No description provided for @queueColumnLegalDeadline.
  ///
  /// In en, this message translates to:
  /// **'Legal deadline'**
  String get queueColumnLegalDeadline;

  /// No description provided for @queueColumnTargetDeadline.
  ///
  /// In en, this message translates to:
  /// **'Target deadline'**
  String get queueColumnTargetDeadline;

  /// No description provided for @queueEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get queueEmptyValue;

  /// No description provided for @queueNoCaseNumber.
  ///
  /// In en, this message translates to:
  /// **'No case number'**
  String get queueNoCaseNumber;

  /// No description provided for @queueUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get queueUnassigned;

  /// No description provided for @queueNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get queueNoCategory;

  /// No description provided for @queueNoSeverity.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get queueNoSeverity;

  /// No description provided for @queueItemCase.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get queueItemCase;

  /// No description provided for @queueItemCaseGroup.
  ///
  /// In en, this message translates to:
  /// **'Case group'**
  String get queueItemCaseGroup;

  /// No description provided for @queueItemInvitationFile.
  ///
  /// In en, this message translates to:
  /// **'Invitation file'**
  String get queueItemInvitationFile;

  /// No description provided for @queueKindReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get queueKindReport;

  /// No description provided for @queueKindAppeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get queueKindAppeal;

  /// No description provided for @queueKindGuestComplaint.
  ///
  /// In en, this message translates to:
  /// **'Guest complaint'**
  String get queueKindGuestComplaint;

  /// No description provided for @queueKindEventReview.
  ///
  /// In en, this message translates to:
  /// **'Event review'**
  String get queueKindEventReview;

  /// No description provided for @queueKindStaffReport.
  ///
  /// In en, this message translates to:
  /// **'Staff report'**
  String get queueKindStaffReport;

  /// No description provided for @queueTargetEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get queueTargetEvent;

  /// No description provided for @queueTargetUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get queueTargetUser;

  /// No description provided for @queueTargetAvatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get queueTargetAvatar;

  /// No description provided for @queueTargetCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Cover photo'**
  String get queueTargetCoverPhoto;

  /// No description provided for @queueTargetMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get queueTargetMessage;

  /// No description provided for @queueTargetInvitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get queueTargetInvitation;

  /// No description provided for @queueTargetPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get queueTargetPlatform;

  /// No description provided for @queueTargetPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get queueTargetPhoto;

  /// No description provided for @queueStatusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get queueStatusReceived;

  /// No description provided for @queueStatusTriaged.
  ///
  /// In en, this message translates to:
  /// **'Triaged'**
  String get queueStatusTriaged;

  /// No description provided for @queueStatusDecided.
  ///
  /// In en, this message translates to:
  /// **'Decided'**
  String get queueStatusDecided;

  /// No description provided for @queueStatusAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get queueStatusAnswered;

  /// No description provided for @queueStatusAppealed.
  ///
  /// In en, this message translates to:
  /// **'Appealed'**
  String get queueStatusAppealed;

  /// No description provided for @queueStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get queueStatusClosed;

  /// No description provided for @queueDeadlineOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get queueDeadlineOverdue;

  /// No description provided for @queueDeadlineAlerted.
  ///
  /// In en, this message translates to:
  /// **'80 % of the time used'**
  String get queueDeadlineAlerted;

  /// No description provided for @queueDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in {count} day} other{in {count} days}}'**
  String queueDueInDays(int count);

  /// No description provided for @queueDueInHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in {count} hour} other{in {count} hours}}'**
  String queueDueInHours(int count);

  /// No description provided for @queueDueInMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{in {count} minute} other{in {count} minutes}}'**
  String queueDueInMinutes(int count);

  /// No description provided for @queueOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day overdue} other{{count} days overdue}}'**
  String queueOverdueDays(int count);

  /// No description provided for @queueOverdueHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} hour overdue} other{{count} hours overdue}}'**
  String queueOverdueHours(int count);

  /// No description provided for @queueOverdueMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} minute overdue} other{{count} minutes overdue}}'**
  String queueOverdueMinutes(int count);

  /// No description provided for @queueEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The queue is empty'**
  String get queueEmptyTitle;

  /// No description provided for @queueEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'No open cases match. New reports appear here.'**
  String get queueEmptyDescription;

  /// No description provided for @queueEmptyFilteredDescription.
  ///
  /// In en, this message translates to:
  /// **'No items match these filters.'**
  String get queueEmptyFilteredDescription;

  /// No description provided for @queueErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load the queue'**
  String get queueErrorTitle;

  /// No description provided for @queueErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get queueErrorDescription;

  /// No description provided for @queueOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get queueOfflineTitle;

  /// No description provided for @queueOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get queueOfflineDescription;

  /// No description provided for @queueRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get queueRetry;

  /// No description provided for @queuePagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String queuePagination(int page, int pages);

  /// No description provided for @queueOpenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Opening a case is not available yet.'**
  String get queueOpenUnavailable;

  /// No description provided for @queueCategoryR1.
  ///
  /// In en, this message translates to:
  /// **'R1 · Threat or dangerous behavior'**
  String get queueCategoryR1;

  /// No description provided for @queueCategoryR2.
  ///
  /// In en, this message translates to:
  /// **'R2 · Suspected minor'**
  String get queueCategoryR2;

  /// No description provided for @queueCategoryR3.
  ///
  /// In en, this message translates to:
  /// **'R3 · Sexual content or solicitation'**
  String get queueCategoryR3;

  /// No description provided for @queueCategoryR4.
  ///
  /// In en, this message translates to:
  /// **'R4 · Fraud, undisclosed money, phishing'**
  String get queueCategoryR4;

  /// No description provided for @queueCategoryR5.
  ///
  /// In en, this message translates to:
  /// **'R5 · Illegal content'**
  String get queueCategoryR5;

  /// No description provided for @queueCategoryR6.
  ///
  /// In en, this message translates to:
  /// **'R6 · Harassment or stalking'**
  String get queueCategoryR6;

  /// No description provided for @queueCategoryR7.
  ///
  /// In en, this message translates to:
  /// **'R7 · Discrimination'**
  String get queueCategoryR7;

  /// No description provided for @queueCategoryR8.
  ///
  /// In en, this message translates to:
  /// **'R8 · Restricted advertising'**
  String get queueCategoryR8;

  /// No description provided for @queueCategoryR9.
  ///
  /// In en, this message translates to:
  /// **'R9 · Organizer no-show or event differs from its card'**
  String get queueCategoryR9;

  /// No description provided for @queueCategoryR10.
  ///
  /// In en, this message translates to:
  /// **'R10 · Participant no-show pattern'**
  String get queueCategoryR10;

  /// No description provided for @queueCategoryR11.
  ///
  /// In en, this message translates to:
  /// **'R11 · Spam'**
  String get queueCategoryR11;

  /// No description provided for @queueCategoryR12.
  ///
  /// In en, this message translates to:
  /// **'R12 · Impersonation'**
  String get queueCategoryR12;

  /// No description provided for @queueCategoryR13.
  ///
  /// In en, this message translates to:
  /// **'R13 · My image without consent'**
  String get queueCategoryR13;

  /// No description provided for @queueCategoryR14.
  ///
  /// In en, this message translates to:
  /// **'R14 · Political assembly'**
  String get queueCategoryR14;

  /// No description provided for @queueCategoryR15.
  ///
  /// In en, this message translates to:
  /// **'R15 · Platform action'**
  String get queueCategoryR15;

  /// No description provided for @queueCategoryR16.
  ///
  /// In en, this message translates to:
  /// **'R16 · Other'**
  String get queueCategoryR16;

  /// No description provided for @queueCategoryR17.
  ///
  /// In en, this message translates to:
  /// **'R17 · Sexual-purpose or dating event'**
  String get queueCategoryR17;

  /// No description provided for @caseBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the queue'**
  String get caseBack;

  /// No description provided for @caseTitle.
  ///
  /// In en, this message translates to:
  /// **'Case {number}'**
  String caseTitle(String number);

  /// No description provided for @caseRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get caseRefresh;

  /// No description provided for @caseRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get caseRetry;

  /// No description provided for @caseLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the case'**
  String get caseLoading;

  /// No description provided for @caseErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The case did not load'**
  String get caseErrorTitle;

  /// No description provided for @caseErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get caseErrorDescription;

  /// No description provided for @caseOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get caseOfflineTitle;

  /// No description provided for @caseOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get caseOfflineDescription;

  /// No description provided for @caseNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Case not found'**
  String get caseNotFoundTitle;

  /// No description provided for @caseNotFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed or the link is wrong.'**
  String get caseNotFoundDescription;

  /// No description provided for @caseAssignToMe.
  ///
  /// In en, this message translates to:
  /// **'Assign to me'**
  String get caseAssignToMe;

  /// No description provided for @caseAssignTo.
  ///
  /// In en, this message translates to:
  /// **'Assign to {name}'**
  String caseAssignTo(String name);

  /// No description provided for @caseUnassign.
  ///
  /// In en, this message translates to:
  /// **'Unassign'**
  String get caseUnassign;

  /// No description provided for @caseAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}.'**
  String caseAssignedTo(String name);

  /// No description provided for @caseUnassigned.
  ///
  /// In en, this message translates to:
  /// **'The case is now unassigned.'**
  String get caseUnassigned;

  /// No description provided for @caseAssignErrorClosed.
  ///
  /// In en, this message translates to:
  /// **'The case is closed and cannot be reassigned.'**
  String get caseAssignErrorClosed;

  /// No description provided for @caseAssignErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'That person cannot be assigned to cases.'**
  String get caseAssignErrorInvalid;

  /// No description provided for @caseAssignErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot assign cases.'**
  String get caseAssignErrorForbidden;

  /// No description provided for @caseAssignError.
  ///
  /// In en, this message translates to:
  /// **'The assignment did not go through. Try again.'**
  String get caseAssignError;

  /// No description provided for @caseSectionOverview.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get caseSectionOverview;

  /// No description provided for @caseFactKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get caseFactKind;

  /// No description provided for @caseFactSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get caseFactSource;

  /// No description provided for @caseFactStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get caseFactStatus;

  /// No description provided for @caseFactSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get caseFactSeverity;

  /// No description provided for @caseFactSuggestedSeverity.
  ///
  /// In en, this message translates to:
  /// **'Suggested severity'**
  String get caseFactSuggestedSeverity;

  /// No description provided for @caseFactCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get caseFactCategory;

  /// No description provided for @caseFactAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get caseFactAssignee;

  /// No description provided for @caseFactReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get caseFactReceived;

  /// No description provided for @caseFactLegalDeadline.
  ///
  /// In en, this message translates to:
  /// **'Legal deadline'**
  String get caseFactLegalDeadline;

  /// No description provided for @caseFactTargetDeadline.
  ///
  /// In en, this message translates to:
  /// **'Target deadline'**
  String get caseFactTargetDeadline;

  /// No description provided for @caseFactTriageDeadline.
  ///
  /// In en, this message translates to:
  /// **'Triage deadline'**
  String get caseFactTriageDeadline;

  /// No description provided for @caseFactReviewDue.
  ///
  /// In en, this message translates to:
  /// **'Review due'**
  String get caseFactReviewDue;

  /// No description provided for @caseFactOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get caseFactOutcome;

  /// No description provided for @caseFactBadFaith.
  ///
  /// In en, this message translates to:
  /// **'Bad-faith report'**
  String get caseFactBadFaith;

  /// No description provided for @caseFactGroup.
  ///
  /// In en, this message translates to:
  /// **'Case group'**
  String get caseFactGroup;

  /// No description provided for @caseYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get caseYes;

  /// No description provided for @caseNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get caseNo;

  /// No description provided for @caseNone.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get caseNone;

  /// No description provided for @caseSourceApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get caseSourceApp;

  /// No description provided for @caseSourceWebForm.
  ///
  /// In en, this message translates to:
  /// **'Web form (guest)'**
  String get caseSourceWebForm;

  /// No description provided for @caseSourceStaff.
  ///
  /// In en, this message translates to:
  /// **'Registered by staff'**
  String get caseSourceStaff;

  /// No description provided for @caseSourceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get caseSourceSystem;

  /// No description provided for @caseOutcomeActionTaken.
  ///
  /// In en, this message translates to:
  /// **'Action taken'**
  String get caseOutcomeActionTaken;

  /// No description provided for @caseOutcomeNoViolation.
  ///
  /// In en, this message translates to:
  /// **'No violation found'**
  String get caseOutcomeNoViolation;

  /// No description provided for @caseDeadlineOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue: {relative}'**
  String caseDeadlineOverdue(String relative);

  /// No description provided for @caseDeadlineAlerted.
  ///
  /// In en, this message translates to:
  /// **'80 % of the time used: {relative}'**
  String caseDeadlineAlerted(String relative);

  /// No description provided for @caseDeadlineValue.
  ///
  /// In en, this message translates to:
  /// **'{relative}, {absolute}'**
  String caseDeadlineValue(String relative, String absolute);

  /// No description provided for @caseGroupValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} case from the same target} other{{count} cases from the same target}}'**
  String caseGroupValue(int count);

  /// No description provided for @caseInvitationFileValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} report on the sender} other{{count} reports on the sender}}'**
  String caseInvitationFileValue(int count);

  /// No description provided for @caseOpenGroup.
  ///
  /// In en, this message translates to:
  /// **'Open the case group'**
  String get caseOpenGroup;

  /// No description provided for @caseOpenInvitationFile.
  ///
  /// In en, this message translates to:
  /// **'Open the invitation file'**
  String get caseOpenInvitationFile;

  /// No description provided for @caseSectionReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get caseSectionReport;

  /// No description provided for @caseNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No text: a one-tap report.'**
  String get caseNoDescription;

  /// No description provided for @caseFactReporter.
  ///
  /// In en, this message translates to:
  /// **'Reporter'**
  String get caseFactReporter;

  /// No description provided for @caseReporterGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest (no account)'**
  String get caseReporterGuest;

  /// No description provided for @caseFactReporterEmail.
  ///
  /// In en, this message translates to:
  /// **'Reporter e-mail'**
  String get caseFactReporterEmail;

  /// No description provided for @caseFactHappenedOffline.
  ///
  /// In en, this message translates to:
  /// **'Happened offline'**
  String get caseFactHappenedOffline;

  /// No description provided for @caseFactOfflineDate.
  ///
  /// In en, this message translates to:
  /// **'Offline date'**
  String get caseFactOfflineDate;

  /// No description provided for @caseFactContactAllowed.
  ///
  /// In en, this message translates to:
  /// **'Contact allowed'**
  String get caseFactContactAllowed;

  /// No description provided for @caseFactDepicted.
  ///
  /// In en, this message translates to:
  /// **'Reporter is the depicted person'**
  String get caseFactDepicted;

  /// No description provided for @caseSectionEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get caseSectionEvidence;

  /// No description provided for @caseNoEvidence.
  ///
  /// In en, this message translates to:
  /// **'No evidence images.'**
  String get caseNoEvidence;

  /// No description provided for @caseEvidenceViewer.
  ///
  /// In en, this message translates to:
  /// **'Evidence of the report'**
  String get caseEvidenceViewer;

  /// No description provided for @caseSectionTarget.
  ///
  /// In en, this message translates to:
  /// **'Target as it was reported'**
  String get caseSectionTarget;

  /// No description provided for @caseFactTargetType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get caseFactTargetType;

  /// No description provided for @caseFactTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get caseFactTargetTitle;

  /// No description provided for @caseFactTargetOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get caseFactTargetOwner;

  /// No description provided for @caseFactCaptured.
  ///
  /// In en, this message translates to:
  /// **'Captured'**
  String get caseFactCaptured;

  /// No description provided for @caseTargetRemoved.
  ///
  /// In en, this message translates to:
  /// **'The content has been removed. This is the snapshot taken when it was reported.'**
  String get caseTargetRemoved;

  /// No description provided for @caseNoSnapshot.
  ///
  /// In en, this message translates to:
  /// **'No snapshot of the target was kept.'**
  String get caseNoSnapshot;

  /// No description provided for @caseSnapshotNoDetails.
  ///
  /// In en, this message translates to:
  /// **'The snapshot has no further details.'**
  String get caseSnapshotNoDetails;

  /// No description provided for @caseFactDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get caseFactDescription;

  /// No description provided for @caseFactStartsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get caseFactStartsAt;

  /// No description provided for @caseFactPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get caseFactPlace;

  /// No description provided for @caseFactAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get caseFactAbout;

  /// No description provided for @caseFactInvitationText.
  ///
  /// In en, this message translates to:
  /// **'Invitation text'**
  String get caseFactInvitationText;

  /// No description provided for @caseFactSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get caseFactSender;

  /// No description provided for @caseFactEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get caseFactEvent;

  /// No description provided for @caseFactMessage.
  ///
  /// In en, this message translates to:
  /// **'Reported message'**
  String get caseFactMessage;

  /// No description provided for @caseSnapshotHistory.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get caseSnapshotHistory;

  /// No description provided for @caseSnapshotMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages around it'**
  String get caseSnapshotMessages;

  /// No description provided for @caseSnapshotMessageReported.
  ///
  /// In en, this message translates to:
  /// **'reported'**
  String get caseSnapshotMessageReported;

  /// No description provided for @caseSnapshotMessageLine.
  ///
  /// In en, this message translates to:
  /// **'{sender}: {text}'**
  String caseSnapshotMessageLine(String sender, String text);

  /// No description provided for @caseSnapshotPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos in the snapshot'**
  String get caseSnapshotPhotos;

  /// No description provided for @caseSnapshotViewer.
  ///
  /// In en, this message translates to:
  /// **'Snapshot photos'**
  String get caseSnapshotViewer;

  /// No description provided for @caseOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open the owner\'s profile'**
  String get caseOpenProfile;

  /// No description provided for @caseOpenEvent.
  ///
  /// In en, this message translates to:
  /// **'Open the event card'**
  String get caseOpenEvent;

  /// No description provided for @caseSectionReporterCases.
  ///
  /// In en, this message translates to:
  /// **'Earlier cases of the reporter'**
  String get caseSectionReporterCases;

  /// No description provided for @caseSectionOwnerCases.
  ///
  /// In en, this message translates to:
  /// **'Earlier cases about the target\'s owner'**
  String get caseSectionOwnerCases;

  /// No description provided for @caseHistoryFiled.
  ///
  /// In en, this message translates to:
  /// **'Reports filed'**
  String get caseHistoryFiled;

  /// No description provided for @caseHistoryBadFaith.
  ///
  /// In en, this message translates to:
  /// **'Filed in bad faith'**
  String get caseHistoryBadFaith;

  /// No description provided for @caseHistoryAgainst.
  ///
  /// In en, this message translates to:
  /// **'Cases against'**
  String get caseHistoryAgainst;

  /// No description provided for @caseHistoryActions.
  ///
  /// In en, this message translates to:
  /// **'Actions in the last 12 months'**
  String get caseHistoryActions;

  /// No description provided for @caseListColumnReporter.
  ///
  /// In en, this message translates to:
  /// **'Reporter'**
  String get caseListColumnReporter;

  /// No description provided for @caseListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No other cases'**
  String get caseListEmptyTitle;

  /// No description provided for @caseListEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Nothing earlier is on record.'**
  String get caseListEmptyDescription;

  /// No description provided for @caseListErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The list did not load'**
  String get caseListErrorTitle;

  /// No description provided for @caseListErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get caseListErrorDescription;

  /// No description provided for @caseListTableLabelReporter.
  ///
  /// In en, this message translates to:
  /// **'Earlier cases of the reporter'**
  String get caseListTableLabelReporter;

  /// No description provided for @caseListTableLabelOwner.
  ///
  /// In en, this message translates to:
  /// **'Earlier cases about the target\'s owner'**
  String get caseListTableLabelOwner;

  /// No description provided for @caseSectionActions.
  ///
  /// In en, this message translates to:
  /// **'Earlier actions'**
  String get caseSectionActions;

  /// No description provided for @caseNoActions.
  ///
  /// In en, this message translates to:
  /// **'No actions on this case yet.'**
  String get caseNoActions;

  /// No description provided for @caseActionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Actions on the case'**
  String get caseActionsLabel;

  /// No description provided for @caseActionInterim.
  ///
  /// In en, this message translates to:
  /// **'interim'**
  String get caseActionInterim;

  /// No description provided for @caseActionLine.
  ///
  /// In en, this message translates to:
  /// **'{type} ({status})'**
  String caseActionLine(String type, String status);

  /// No description provided for @caseActionLineInterim.
  ///
  /// In en, this message translates to:
  /// **'{type}, interim ({status})'**
  String caseActionLineInterim(String type, String status);

  /// No description provided for @caseActionDetail.
  ///
  /// In en, this message translates to:
  /// **'{rule}: {reason}'**
  String caseActionDetail(String rule, String reason);

  /// No description provided for @caseActionApproveEvent.
  ///
  /// In en, this message translates to:
  /// **'Event approved'**
  String get caseActionApproveEvent;

  /// No description provided for @caseActionDeclineEvent.
  ///
  /// In en, this message translates to:
  /// **'Event declined'**
  String get caseActionDeclineEvent;

  /// No description provided for @caseActionHideContent.
  ///
  /// In en, this message translates to:
  /// **'Content hidden'**
  String get caseActionHideContent;

  /// No description provided for @caseActionRemoveContent.
  ///
  /// In en, this message translates to:
  /// **'Content removed'**
  String get caseActionRemoveContent;

  /// No description provided for @caseActionHideProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo hidden'**
  String get caseActionHideProfilePhoto;

  /// No description provided for @caseActionUnpublishEvent.
  ///
  /// In en, this message translates to:
  /// **'Event unpublished'**
  String get caseActionUnpublishEvent;

  /// No description provided for @caseActionCancelEvent.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled'**
  String get caseActionCancelEvent;

  /// No description provided for @caseActionWarn.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get caseActionWarn;

  /// No description provided for @caseActionRestrict.
  ///
  /// In en, this message translates to:
  /// **'Restriction'**
  String get caseActionRestrict;

  /// No description provided for @caseActionSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get caseActionSuspend;

  /// No description provided for @caseActionBan.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get caseActionBan;

  /// No description provided for @caseActionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get caseActionRestore;

  /// No description provided for @caseActionLiftAutomatedDecision.
  ///
  /// In en, this message translates to:
  /// **'Automated decision lifted'**
  String get caseActionLiftAutomatedDecision;

  /// No description provided for @caseActionStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'scheduled'**
  String get caseActionStatusScheduled;

  /// No description provided for @caseActionStatusActive.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get caseActionStatusActive;

  /// No description provided for @caseActionStatusEnded.
  ///
  /// In en, this message translates to:
  /// **'ended'**
  String get caseActionStatusEnded;

  /// No description provided for @caseActionStatusReverted.
  ///
  /// In en, this message translates to:
  /// **'reverted'**
  String get caseActionStatusReverted;

  /// No description provided for @caseSectionReply.
  ///
  /// In en, this message translates to:
  /// **'Reply to the reporter'**
  String get caseSectionReply;

  /// No description provided for @caseNoReply.
  ///
  /// In en, this message translates to:
  /// **'No reply has been sent yet.'**
  String get caseNoReply;

  /// No description provided for @caseReplySent.
  ///
  /// In en, this message translates to:
  /// **'Sent {time} by {name}'**
  String caseReplySent(String time, String name);

  /// No description provided for @caseReplyAppealUntil.
  ///
  /// In en, this message translates to:
  /// **'Can be appealed until {time}'**
  String caseReplyAppealUntil(String time);

  /// No description provided for @caseSectionTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get caseSectionTimeline;

  /// No description provided for @caseTimelineLabel.
  ///
  /// In en, this message translates to:
  /// **'Case timeline'**
  String get caseTimelineLabel;

  /// No description provided for @caseNoTimeline.
  ///
  /// In en, this message translates to:
  /// **'No steps yet.'**
  String get caseNoTimeline;

  /// No description provided for @caseTimelineSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get caseTimelineSystem;

  /// No description provided for @caseGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Case group'**
  String get caseGroupTitle;

  /// No description provided for @caseFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation file'**
  String get caseFileTitle;

  /// No description provided for @caseGroupTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Cases of the group'**
  String get caseGroupTableLabel;

  /// No description provided for @caseGroupNote.
  ///
  /// In en, this message translates to:
  /// **'Every reporter of this group gets a reply.'**
  String get caseGroupNote;

  /// No description provided for @caseGroupEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No cases in this group'**
  String get caseGroupEmptyTitle;

  /// No description provided for @caseGroupEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'The group has no member cases.'**
  String get caseGroupEmptyDescription;

  /// No description provided for @caseGroupPagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String caseGroupPagination(int page, int pages);

  /// No description provided for @caseSectionTriage.
  ///
  /// In en, this message translates to:
  /// **'Triage'**
  String get caseSectionTriage;

  /// No description provided for @caseTriageIntro.
  ///
  /// In en, this message translates to:
  /// **'Set the severity of this case. The server recomputes the target deadline; the legal deadline does not change.'**
  String get caseTriageIntro;

  /// No description provided for @caseTriageSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested severity: {severity}'**
  String caseTriageSuggested(String severity);

  /// No description provided for @caseTriageRepetition.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No actions of the same level in the last 12 months.} one{{count} action of the same level in the last 12 months.} other{{count} actions of the same level in the last 12 months.}}'**
  String caseTriageRepetition(int count);

  /// No description provided for @caseTriageRule.
  ///
  /// In en, this message translates to:
  /// **'Two actions of the same level within 12 months raise the next case one level.'**
  String get caseTriageRule;

  /// No description provided for @caseTriageGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get caseTriageGroupLabel;

  /// No description provided for @caseTriageS1.
  ///
  /// In en, this message translates to:
  /// **'Interim measure at once'**
  String get caseTriageS1;

  /// No description provided for @caseTriageS2.
  ///
  /// In en, this message translates to:
  /// **'Content removed or suspension for 7 to 30 days'**
  String get caseTriageS2;

  /// No description provided for @caseTriageS3.
  ///
  /// In en, this message translates to:
  /// **'Warning or correction'**
  String get caseTriageS3;

  /// No description provided for @caseTriageS4.
  ///
  /// In en, this message translates to:
  /// **'Automated restriction'**
  String get caseTriageS4;

  /// No description provided for @caseTriageNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get caseTriageNoteLabel;

  /// No description provided for @caseTriageNoteHelper.
  ///
  /// In en, this message translates to:
  /// **'Visible to staff only.'**
  String get caseTriageNoteHelper;

  /// No description provided for @caseTriageSubmit.
  ///
  /// In en, this message translates to:
  /// **'Set severity'**
  String get caseTriageSubmit;

  /// No description provided for @caseTriageSaved.
  ///
  /// In en, this message translates to:
  /// **'Severity set to {severity}.'**
  String caseTriageSaved(String severity);

  /// No description provided for @caseTriageErrorClosed.
  ///
  /// In en, this message translates to:
  /// **'The case is closed and cannot be triaged.'**
  String get caseTriageErrorClosed;

  /// No description provided for @caseTriageErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot triage cases.'**
  String get caseTriageErrorForbidden;

  /// No description provided for @caseTriageErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Case not found.'**
  String get caseTriageErrorNotFound;

  /// No description provided for @caseTriageError.
  ///
  /// In en, this message translates to:
  /// **'The severity was not saved. Try again.'**
  String get caseTriageError;

  /// No description provided for @caseInterimBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Interim measure pending'**
  String get caseInterimBannerTitle;

  /// No description provided for @caseInterimBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'This S1 case needs an interim measure: hide the content or suspend pending review. It stays flagged until one is applied.'**
  String get caseInterimBannerMessage;

  /// No description provided for @caseInterimDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Interim measure required'**
  String get caseInterimDialogTitle;

  /// No description provided for @caseInterimDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'An S1 case needs an interim measure at once: hide the content or suspend pending review. If you apply it later, the case stays flagged until it is applied.'**
  String get caseInterimDialogDescription;

  /// No description provided for @caseInterimDialogUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Applying an action is not available yet.'**
  String get caseInterimDialogUnavailable;

  /// No description provided for @caseInterimDialogLater.
  ///
  /// In en, this message translates to:
  /// **'Apply later'**
  String get caseInterimDialogLater;
}

class _AdminModerationLocalizationsDelegate
    extends LocalizationsDelegate<AdminModerationLocalizations> {
  const _AdminModerationLocalizationsDelegate();

  @override
  Future<AdminModerationLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminModerationLocalizations>(
      lookupAdminModerationLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminModerationLocalizationsDelegate old) => false;
}

AdminModerationLocalizations lookupAdminModerationLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminModerationLocalizationsEn();
    case 'kk':
      return AdminModerationLocalizationsKk();
    case 'ru':
      return AdminModerationLocalizationsRu();
  }

  throw FlutterError(
    'AdminModerationLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
