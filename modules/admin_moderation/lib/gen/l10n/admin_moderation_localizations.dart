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

  /// No description provided for @moderationScreensLabel.
  ///
  /// In en, this message translates to:
  /// **'Moderation screens'**
  String get moderationScreensLabel;

  /// No description provided for @moderationLinkQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get moderationLinkQueue;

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

  /// No description provided for @queueColumnKindCategory.
  ///
  /// In en, this message translates to:
  /// **'Kind and category'**
  String get queueColumnKindCategory;

  /// No description provided for @queueColumnTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get queueColumnTarget;

  /// No description provided for @queueReportsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} report} other{{count} reports}}'**
  String queueReportsCount(int count);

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

  /// No description provided for @queueColumnStatusAssignee.
  ///
  /// In en, this message translates to:
  /// **'Status and assignee'**
  String get queueColumnStatusAssignee;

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

  /// No description provided for @caseChangeAssignee.
  ///
  /// In en, this message translates to:
  /// **'Change assignee'**
  String get caseChangeAssignee;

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

  /// Read by screen readers for the severity code S1 to S4.
  ///
  /// In en, this message translates to:
  /// **'Severity level {level}'**
  String severitySpoken(int level);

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

  /// No description provided for @caseSeverityNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set at triage'**
  String get caseSeverityNotSet;

  /// No description provided for @caseActionNoticeTriageTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the severity first'**
  String get caseActionNoticeTriageTitle;

  /// No description provided for @caseActionNoticeTriage.
  ///
  /// In en, this message translates to:
  /// **'A permanent ban needs a severity set at triage. The category default is only a suggestion. Close this dialog, set the severity in the triage section of the case, then apply the ban.'**
  String get caseActionNoticeTriage;

  /// No description provided for @caseActionErrorTriageRequired.
  ///
  /// In en, this message translates to:
  /// **'The ban was not applied: the severity of this case is not set at triage. Close this dialog and set it in the triage section.'**
  String get caseActionErrorTriageRequired;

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

  /// No description provided for @caseInterimDialogLater.
  ///
  /// In en, this message translates to:
  /// **'Apply later'**
  String get caseInterimDialogLater;

  /// No description provided for @caseActionApplyButton.
  ///
  /// In en, this message translates to:
  /// **'Apply action'**
  String get caseActionApplyButton;

  /// No description provided for @caseActionDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply action'**
  String get caseActionDialogTitle;

  /// No description provided for @caseActionDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'The user is told the rule, the facts and how to appeal. The action is logged and cannot be edited or deleted.'**
  String get caseActionDialogDescription;

  /// No description provided for @caseActionInterimDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply interim measure'**
  String get caseActionInterimDialogTitle;

  /// No description provided for @caseActionInterimDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Hide the content or suspend the account pending review. The action is logged as an interim measure.'**
  String get caseActionInterimDialogDescription;

  /// No description provided for @caseActionRestoreDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get caseActionRestoreDialogTitle;

  /// No description provided for @caseActionRestoreDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Reverts the earlier action: {action}.'**
  String caseActionRestoreDialogDescription(String action);

  /// No description provided for @caseActionSubmit.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get caseActionSubmit;

  /// No description provided for @caseActionRestoreSubmit.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get caseActionRestoreSubmit;

  /// No description provided for @caseActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get caseActionCancel;

  /// No description provided for @caseActionTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get caseActionTypeLabel;

  /// No description provided for @caseActionTypePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose an action'**
  String get caseActionTypePlaceholder;

  /// No description provided for @caseActionChoiceApproveEvent.
  ///
  /// In en, this message translates to:
  /// **'Approve the event'**
  String get caseActionChoiceApproveEvent;

  /// No description provided for @caseActionChoiceDeclineEvent.
  ///
  /// In en, this message translates to:
  /// **'Decline the event'**
  String get caseActionChoiceDeclineEvent;

  /// No description provided for @caseActionChoiceHideContent.
  ///
  /// In en, this message translates to:
  /// **'Hide content'**
  String get caseActionChoiceHideContent;

  /// No description provided for @caseActionChoiceRemoveContent.
  ///
  /// In en, this message translates to:
  /// **'Remove content'**
  String get caseActionChoiceRemoveContent;

  /// No description provided for @caseActionChoiceHideProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Hide profile photo'**
  String get caseActionChoiceHideProfilePhoto;

  /// No description provided for @caseActionChoiceUnpublishEvent.
  ///
  /// In en, this message translates to:
  /// **'Unpublish the event'**
  String get caseActionChoiceUnpublishEvent;

  /// No description provided for @caseActionChoiceCancelEvent.
  ///
  /// In en, this message translates to:
  /// **'Cancel the event'**
  String get caseActionChoiceCancelEvent;

  /// No description provided for @caseActionChoiceWarn.
  ///
  /// In en, this message translates to:
  /// **'Warn the user'**
  String get caseActionChoiceWarn;

  /// No description provided for @caseActionChoiceRestrict.
  ///
  /// In en, this message translates to:
  /// **'Restrict the user'**
  String get caseActionChoiceRestrict;

  /// No description provided for @caseActionChoiceSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend the account'**
  String get caseActionChoiceSuspend;

  /// No description provided for @caseActionChoiceBan.
  ///
  /// In en, this message translates to:
  /// **'Ban permanently'**
  String get caseActionChoiceBan;

  /// No description provided for @caseActionChoiceRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get caseActionChoiceRestore;

  /// No description provided for @caseActionChoiceLiftAutomatedDecision.
  ///
  /// In en, this message translates to:
  /// **'Lift an automated decision'**
  String get caseActionChoiceLiftAutomatedDecision;

  /// No description provided for @caseActionRuleLabel.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get caseActionRuleLabel;

  /// No description provided for @caseActionRulePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose a rule'**
  String get caseActionRulePlaceholder;

  /// No description provided for @caseActionRuleLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Rule (optional)'**
  String get caseActionRuleLabelOptional;

  /// No description provided for @caseActionRuleHelper.
  ///
  /// In en, this message translates to:
  /// **'Cited to the user.'**
  String get caseActionRuleHelper;

  /// No description provided for @caseActionReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get caseActionReasonLabel;

  /// No description provided for @caseActionReasonLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get caseActionReasonLabelOptional;

  /// No description provided for @caseActionReasonHelper.
  ///
  /// In en, this message translates to:
  /// **'The facts relied on. The user sees them.'**
  String get caseActionReasonHelper;

  /// No description provided for @caseActionRestrictionLabel.
  ///
  /// In en, this message translates to:
  /// **'Restriction'**
  String get caseActionRestrictionLabel;

  /// No description provided for @caseActionRestrictionNoPublicEvents.
  ///
  /// In en, this message translates to:
  /// **'No Public Event creation'**
  String get caseActionRestrictionNoPublicEvents;

  /// No description provided for @caseActionRestrictionApprovalOnly.
  ///
  /// In en, this message translates to:
  /// **'Approval-only joining'**
  String get caseActionRestrictionApprovalOnly;

  /// No description provided for @caseActionRestrictionInvitationCooldown.
  ///
  /// In en, this message translates to:
  /// **'Invitation cooldown'**
  String get caseActionRestrictionInvitationCooldown;

  /// No description provided for @caseActionDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration, days'**
  String get caseActionDurationLabel;

  /// No description provided for @caseActionDurationHelper.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} days.'**
  String caseActionDurationHelper(int min, int max);

  /// No description provided for @caseActionEvidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Evidence reference (optional)'**
  String get caseActionEvidenceLabel;

  /// No description provided for @caseActionEvidenceHelper.
  ///
  /// In en, this message translates to:
  /// **'A screenshot, a document or a link.'**
  String get caseActionEvidenceHelper;

  /// No description provided for @caseActionAuthorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Authority order reference (optional)'**
  String get caseActionAuthorityLabel;

  /// No description provided for @caseActionAuthorityHelper.
  ///
  /// In en, this message translates to:
  /// **'Fill in when content is removed on an order of an authority. Note the deadline of the order in the reason.'**
  String get caseActionAuthorityHelper;

  /// No description provided for @caseActionFollowUpLabel.
  ///
  /// In en, this message translates to:
  /// **'Also suspend the owner (P19)'**
  String get caseActionFollowUpLabel;

  /// No description provided for @caseActionFollowUpDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Suspension, days'**
  String get caseActionFollowUpDurationLabel;

  /// No description provided for @caseActionNoticeBanTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanent ban'**
  String get caseActionNoticeBanTitle;

  /// No description provided for @caseActionNoticeBanCooling.
  ///
  /// In en, this message translates to:
  /// **'On a case that is not S1 the ban takes effect after a 24-hour cooling period. Until then it shows as scheduled.'**
  String get caseActionNoticeBanCooling;

  /// No description provided for @caseActionNoticeBanImmediate.
  ///
  /// In en, this message translates to:
  /// **'On an S1 case the ban takes effect at once.'**
  String get caseActionNoticeBanImmediate;

  /// No description provided for @caseActionNoticeSuspendTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspension'**
  String get caseActionNoticeSuspendTitle;

  /// No description provided for @caseActionNoticeSuspend.
  ///
  /// In en, this message translates to:
  /// **'Future Published events of the user are unpublished, participants are notified and chats are frozen. The account can only use the restricted session.'**
  String get caseActionNoticeSuspend;

  /// No description provided for @caseActionErrorRule.
  ///
  /// In en, this message translates to:
  /// **'Choose the rule the action cites.'**
  String get caseActionErrorRule;

  /// No description provided for @caseActionErrorReason.
  ///
  /// In en, this message translates to:
  /// **'Write the reason.'**
  String get caseActionErrorReason;

  /// No description provided for @caseActionErrorRestriction.
  ///
  /// In en, this message translates to:
  /// **'Choose the restriction.'**
  String get caseActionErrorRestriction;

  /// No description provided for @caseActionErrorDuration.
  ///
  /// In en, this message translates to:
  /// **'Enter {min} to {max} days.'**
  String caseActionErrorDuration(int min, int max);

  /// No description provided for @caseActionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The action was not applied'**
  String get caseActionErrorTitle;

  /// No description provided for @caseActionError.
  ///
  /// In en, this message translates to:
  /// **'Try again.'**
  String get caseActionError;

  /// No description provided for @caseActionErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot apply actions.'**
  String get caseActionErrorForbidden;

  /// No description provided for @caseActionErrorClosed.
  ///
  /// In en, this message translates to:
  /// **'The case is closed.'**
  String get caseActionErrorClosed;

  /// No description provided for @caseActionErrorNotRevertible.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be restored.'**
  String get caseActionErrorNotRevertible;

  /// No description provided for @caseActionErrorAlreadyReverted.
  ///
  /// In en, this message translates to:
  /// **'This action was already restored.'**
  String get caseActionErrorAlreadyReverted;

  /// No description provided for @caseActionErrorTargetNotFound.
  ///
  /// In en, this message translates to:
  /// **'The target was not found. It may have been removed.'**
  String get caseActionErrorTargetNotFound;

  /// No description provided for @caseActionErrorTargetMismatch.
  ///
  /// In en, this message translates to:
  /// **'This action does not fit the target.'**
  String get caseActionErrorTargetMismatch;

  /// No description provided for @caseActionErrorConflict.
  ///
  /// In en, this message translates to:
  /// **'The event changed meanwhile. The case was reloaded. Review it and apply the action again.'**
  String get caseActionErrorConflict;

  /// No description provided for @caseActionErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Case not found.'**
  String get caseActionErrorNotFound;

  /// No description provided for @caseActionApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied: {action}.'**
  String caseActionApplied(String action);

  /// No description provided for @caseActionFollowUpFailed.
  ///
  /// In en, this message translates to:
  /// **'The first action was applied, but the suspension was not. {reason}'**
  String caseActionFollowUpFailed(String reason);

  /// No description provided for @caseActionFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {start} to {end}'**
  String caseActionFromTo(String start, String end);

  /// No description provided for @caseActionScheduledFor.
  ///
  /// In en, this message translates to:
  /// **'Takes effect {date}'**
  String caseActionScheduledFor(String date);

  /// No description provided for @caseActionEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence: {ref}'**
  String caseActionEvidence(String ref);

  /// No description provided for @caseActionAuthorityOrder.
  ///
  /// In en, this message translates to:
  /// **'Authority order: {ref}'**
  String caseActionAuthorityOrder(String ref);

  /// No description provided for @caseActionRejected.
  ///
  /// In en, this message translates to:
  /// **'Not applied: the target changed ({date})'**
  String caseActionRejected(String date);

  /// No description provided for @caseActionRestriction.
  ///
  /// In en, this message translates to:
  /// **'Restriction: {kind}'**
  String caseActionRestriction(String kind);

  /// No description provided for @caseActionRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get caseActionRestoreButton;

  /// No description provided for @caseActionRestoreSemantics.
  ///
  /// In en, this message translates to:
  /// **'Restore: {action}'**
  String caseActionRestoreSemantics(String action);

  /// No description provided for @caseInterimDialogApply.
  ///
  /// In en, this message translates to:
  /// **'Apply interim measure'**
  String get caseInterimDialogApply;

  /// No description provided for @caseInterimBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Apply interim measure'**
  String get caseInterimBannerAction;

  /// No description provided for @moderationRuleP1.
  ///
  /// In en, this message translates to:
  /// **'Violence, terrorism, extremism'**
  String get moderationRuleP1;

  /// No description provided for @moderationRuleP2.
  ///
  /// In en, this message translates to:
  /// **'Incitement of hatred'**
  String get moderationRuleP2;

  /// No description provided for @moderationRuleP3.
  ///
  /// In en, this message translates to:
  /// **'Separatism'**
  String get moderationRuleP3;

  /// No description provided for @moderationRuleP4.
  ///
  /// In en, this message translates to:
  /// **'Promotion of suicide and drugs'**
  String get moderationRuleP4;

  /// No description provided for @moderationRuleP5.
  ///
  /// In en, this message translates to:
  /// **'Pornography and sexual solicitation'**
  String get moderationRuleP5;

  /// No description provided for @moderationRuleP6.
  ///
  /// In en, this message translates to:
  /// **'Fraud and deception'**
  String get moderationRuleP6;

  /// No description provided for @moderationRuleP7.
  ///
  /// In en, this message translates to:
  /// **'Knowingly false information'**
  String get moderationRuleP7;

  /// No description provided for @moderationRuleP8.
  ///
  /// In en, this message translates to:
  /// **'Protected secrets'**
  String get moderationRuleP8;

  /// No description provided for @moderationRuleP9.
  ///
  /// In en, this message translates to:
  /// **'Restricted advertising'**
  String get moderationRuleP9;

  /// No description provided for @moderationRuleP10.
  ///
  /// In en, this message translates to:
  /// **'Undisclosed payment'**
  String get moderationRuleP10;

  /// No description provided for @moderationRuleP11.
  ///
  /// In en, this message translates to:
  /// **'Political assemblies'**
  String get moderationRuleP11;

  /// No description provided for @moderationRuleP12.
  ///
  /// In en, this message translates to:
  /// **'Harassment, threats, doxxing'**
  String get moderationRuleP12;

  /// No description provided for @moderationRuleP13.
  ///
  /// In en, this message translates to:
  /// **'Discrimination'**
  String get moderationRuleP13;

  /// No description provided for @moderationRuleP14.
  ///
  /// In en, this message translates to:
  /// **'Weapons and unsafe activities'**
  String get moderationRuleP14;

  /// No description provided for @moderationRuleP15.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get moderationRuleP15;

  /// No description provided for @moderationRuleP16.
  ///
  /// In en, this message translates to:
  /// **'Impersonation'**
  String get moderationRuleP16;

  /// No description provided for @moderationRuleP17.
  ///
  /// In en, this message translates to:
  /// **'Circumventing enforcement'**
  String get moderationRuleP17;

  /// No description provided for @moderationRuleP18.
  ///
  /// In en, this message translates to:
  /// **'Minors'**
  String get moderationRuleP18;

  /// No description provided for @moderationRuleP19.
  ///
  /// In en, this message translates to:
  /// **'Sexual-purpose or dating event'**
  String get moderationRuleP19;

  /// No description provided for @moderationRuleR1.
  ///
  /// In en, this message translates to:
  /// **'Threat or dangerous behavior'**
  String get moderationRuleR1;

  /// No description provided for @moderationRuleR2.
  ///
  /// In en, this message translates to:
  /// **'Suspected minor'**
  String get moderationRuleR2;

  /// No description provided for @moderationRuleR3.
  ///
  /// In en, this message translates to:
  /// **'Sexual content or solicitation'**
  String get moderationRuleR3;

  /// No description provided for @moderationRuleR4.
  ///
  /// In en, this message translates to:
  /// **'Fraud, undisclosed money, phishing'**
  String get moderationRuleR4;

  /// No description provided for @moderationRuleR5.
  ///
  /// In en, this message translates to:
  /// **'Illegal content'**
  String get moderationRuleR5;

  /// No description provided for @moderationRuleR6.
  ///
  /// In en, this message translates to:
  /// **'Harassment or stalking'**
  String get moderationRuleR6;

  /// No description provided for @moderationRuleR7.
  ///
  /// In en, this message translates to:
  /// **'Discrimination'**
  String get moderationRuleR7;

  /// No description provided for @moderationRuleR8.
  ///
  /// In en, this message translates to:
  /// **'Restricted advertising'**
  String get moderationRuleR8;

  /// No description provided for @moderationRuleR9.
  ///
  /// In en, this message translates to:
  /// **'Organizer no-show or event differs from the card'**
  String get moderationRuleR9;

  /// No description provided for @moderationRuleR10.
  ///
  /// In en, this message translates to:
  /// **'Participant no-show pattern'**
  String get moderationRuleR10;

  /// No description provided for @moderationRuleR11.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get moderationRuleR11;

  /// No description provided for @moderationRuleR12.
  ///
  /// In en, this message translates to:
  /// **'Impersonation'**
  String get moderationRuleR12;

  /// No description provided for @moderationRuleR13.
  ///
  /// In en, this message translates to:
  /// **'My image without consent'**
  String get moderationRuleR13;

  /// No description provided for @moderationRuleR14.
  ///
  /// In en, this message translates to:
  /// **'Political assembly'**
  String get moderationRuleR14;

  /// No description provided for @moderationRuleR15.
  ///
  /// In en, this message translates to:
  /// **'Platform action'**
  String get moderationRuleR15;

  /// No description provided for @moderationRuleR16.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get moderationRuleR16;

  /// No description provided for @moderationRuleR17.
  ///
  /// In en, this message translates to:
  /// **'Sexual-purpose or dating event'**
  String get moderationRuleR17;

  /// No description provided for @caseReplyIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the outcome and a template, then edit the text in the reporter\'s language before you send it.'**
  String get caseReplyIntro;

  /// No description provided for @caseReplyOutcomeGroup.
  ///
  /// In en, this message translates to:
  /// **'Outcome of the report'**
  String get caseReplyOutcomeGroup;

  /// No description provided for @caseReplyOutcomeActionTakenHint.
  ///
  /// In en, this message translates to:
  /// **'Needs an action on this case.'**
  String get caseReplyOutcomeActionTakenHint;

  /// No description provided for @caseReplyOutcomeNoViolationHint.
  ///
  /// In en, this message translates to:
  /// **'The reporter is told that no violation was found.'**
  String get caseReplyOutcomeNoViolationHint;

  /// No description provided for @caseReplyTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get caseReplyTemplateLabel;

  /// No description provided for @caseReplyTemplatePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose a template'**
  String get caseReplyTemplatePlaceholder;

  /// No description provided for @caseReplyTemplatesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading templates'**
  String get caseReplyTemplatesLoading;

  /// No description provided for @caseReplyTemplatesError.
  ///
  /// In en, this message translates to:
  /// **'The reply templates could not be loaded.'**
  String get caseReplyTemplatesError;

  /// No description provided for @caseReplyTemplatesRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get caseReplyTemplatesRetry;

  /// No description provided for @caseReplyTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Reply text'**
  String get caseReplyTextLabel;

  /// No description provided for @caseReplyTextHelper.
  ///
  /// In en, this message translates to:
  /// **'The reporter sees this text in the app. Edit it in the reporter\'s language.'**
  String get caseReplyTextHelper;

  /// No description provided for @caseReplyErrorPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Fill in the parts in curly braces before you send the reply.'**
  String get caseReplyErrorPlaceholder;

  /// No description provided for @caseReplyErrorTooLong.
  ///
  /// In en, this message translates to:
  /// **'The reply is longer than {max} characters.'**
  String caseReplyErrorTooLong(int max);

  /// No description provided for @caseReplyGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Send to every reporter of this target'**
  String get caseReplyGroupLabel;

  /// No description provided for @caseReplyGroupHelper.
  ///
  /// In en, this message translates to:
  /// **'{count} reports are in this group. Each reporter gets the reply and it is logged on each case.'**
  String caseReplyGroupHelper(int count);

  /// No description provided for @caseReplyBadFaithLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark as bad-faith report'**
  String get caseReplyBadFaithLabel;

  /// No description provided for @caseReplyBadFaithHelper.
  ///
  /// In en, this message translates to:
  /// **'Repeated unfounded reports against the same user count as a violation by the reporter.'**
  String get caseReplyBadFaithHelper;

  /// No description provided for @caseReplyEmailNote.
  ///
  /// In en, this message translates to:
  /// **'This is a guest complaint. The reply is sent by e-mail to {email}.'**
  String caseReplyEmailNote(String email);

  /// No description provided for @caseReplyEmailNoteNoAddress.
  ///
  /// In en, this message translates to:
  /// **'This is a guest complaint. The reply is sent by e-mail.'**
  String get caseReplyEmailNoteNoAddress;

  /// No description provided for @caseReplyReportedUserNote.
  ///
  /// In en, this message translates to:
  /// **'The reported user hears of a measure only through the notification of the action, not through this reply.'**
  String get caseReplyReportedUserNote;

  /// No description provided for @caseReplySubmit.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get caseReplySubmit;

  /// No description provided for @caseReplyErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The reply was not sent'**
  String get caseReplyErrorTitle;

  /// No description provided for @caseReplyErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role does not allow sending replies.'**
  String get caseReplyErrorForbidden;

  /// No description provided for @caseReplyErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This case cannot be answered now. It was reloaded.'**
  String get caseReplyErrorNotAllowed;

  /// No description provided for @caseReplyErrorActionRequired.
  ///
  /// In en, this message translates to:
  /// **'\"Action taken\" needs at least one action on this case. Apply an action first, or choose \"No violation found\".'**
  String get caseReplyErrorActionRequired;

  /// No description provided for @caseReplyErrorTemplate.
  ///
  /// In en, this message translates to:
  /// **'The template was not found. Choose another one.'**
  String get caseReplyErrorTemplate;

  /// No description provided for @caseReplyErrorClosed.
  ///
  /// In en, this message translates to:
  /// **'The case is closed.'**
  String get caseReplyErrorClosed;

  /// No description provided for @caseReplyErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'The reply is not valid. Check the template and the text.'**
  String get caseReplyErrorInvalid;

  /// No description provided for @caseReplyError.
  ///
  /// In en, this message translates to:
  /// **'The reply could not be sent. Try again.'**
  String get caseReplyError;

  /// No description provided for @caseReplySentSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Reply sent. The reporter sees the status in the app.'**
  String get caseReplySentSnackbar;

  /// No description provided for @caseReplySentSnackbarGuest.
  ///
  /// In en, this message translates to:
  /// **'Reply sent by e-mail.'**
  String get caseReplySentSnackbarGuest;

  /// No description provided for @caseReplySentSnackbarGroup.
  ///
  /// In en, this message translates to:
  /// **'Reply sent to every reporter of this target.'**
  String get caseReplySentSnackbarGroup;

  /// No description provided for @caseReplyVisibleInApp.
  ///
  /// In en, this message translates to:
  /// **'The reporter sees this status and reply in the app.'**
  String get caseReplyVisibleInApp;

  /// No description provided for @caseReplySentByEmail.
  ///
  /// In en, this message translates to:
  /// **'The reply was sent by e-mail to {email}.'**
  String caseReplySentByEmail(String email);

  /// No description provided for @caseReplySentByEmailNoAddress.
  ///
  /// In en, this message translates to:
  /// **'The reply was sent by e-mail.'**
  String get caseReplySentByEmailNoAddress;

  /// No description provided for @caseEventReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-publication review'**
  String get caseEventReviewTitle;

  /// No description provided for @caseEventReviewPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Post-publication review'**
  String get caseEventReviewPostTitle;

  /// No description provided for @caseEventReviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the event review'**
  String get caseEventReviewLoading;

  /// No description provided for @caseEventReviewErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The event review could not be loaded'**
  String get caseEventReviewErrorTitle;

  /// No description provided for @caseEventReviewErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'The reasons and deadlines of the event are not shown. Try again.'**
  String get caseEventReviewErrorDescription;

  /// No description provided for @caseEventReviewForbidden.
  ///
  /// In en, this message translates to:
  /// **'The event review is not available for your role.'**
  String get caseEventReviewForbidden;

  /// No description provided for @caseEventReviewFactState.
  ///
  /// In en, this message translates to:
  /// **'Event state'**
  String get caseEventReviewFactState;

  /// No description provided for @caseEventReviewFactReasons.
  ///
  /// In en, this message translates to:
  /// **'Review reasons'**
  String get caseEventReviewFactReasons;

  /// No description provided for @caseEventReviewFactRequested.
  ///
  /// In en, this message translates to:
  /// **'Sent to review'**
  String get caseEventReviewFactRequested;

  /// No description provided for @caseEventReviewFactTarget.
  ///
  /// In en, this message translates to:
  /// **'Target decision time'**
  String get caseEventReviewFactTarget;

  /// No description provided for @caseEventReviewFactMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum decision time'**
  String get caseEventReviewFactMaximum;

  /// No description provided for @caseEventStateDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get caseEventStateDraft;

  /// No description provided for @caseEventStateUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get caseEventStateUnderReview;

  /// No description provided for @caseEventStatePublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get caseEventStatePublished;

  /// No description provided for @caseEventStateHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get caseEventStateHidden;

  /// No description provided for @caseEventStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get caseEventStateCancelled;

  /// No description provided for @caseEventStateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get caseEventStateCompleted;

  /// No description provided for @caseEventReasonPilot.
  ///
  /// In en, this message translates to:
  /// **'Pilot review of a Public Event'**
  String get caseEventReasonPilot;

  /// No description provided for @caseEventReasonTwoPerson.
  ///
  /// In en, this message translates to:
  /// **'Two-person Public Event'**
  String get caseEventReasonTwoPerson;

  /// No description provided for @caseEventReasonGenderRestricted.
  ///
  /// In en, this message translates to:
  /// **'Gender restriction'**
  String get caseEventReasonGenderRestricted;

  /// No description provided for @caseEventReasonStopWordAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Ambiguous stop-word match'**
  String get caseEventReasonStopWordAmbiguous;

  /// No description provided for @caseEventReasonStopWordAutoHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden after a stop-word match'**
  String get caseEventReasonStopWordAutoHidden;

  /// No description provided for @caseEventReviewAlwaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Always reviewed'**
  String get caseEventReviewAlwaysTitle;

  /// No description provided for @caseEventReviewAlwaysMessage.
  ///
  /// In en, this message translates to:
  /// **'Two-person Public Events, events with a gender restriction and ambiguous stop-word matches stay in review after 24 hours, also for experienced Organizers.'**
  String get caseEventReviewAlwaysMessage;

  /// No description provided for @caseEventReviewFlaggedTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-approved, flagged for post-publication review'**
  String get caseEventReviewFlaggedTitle;

  /// No description provided for @caseEventReviewFlaggedMessage.
  ///
  /// In en, this message translates to:
  /// **'The event was not decided in time and is published. Keep it published to close this review, or apply an action in the Earlier actions section.'**
  String get caseEventReviewFlaggedMessage;

  /// No description provided for @caseEventReviewPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Published meanwhile'**
  String get caseEventReviewPublishedTitle;

  /// No description provided for @caseEventReviewPublishedMessage.
  ///
  /// In en, this message translates to:
  /// **'The event no longer waits for a decision. Review it after publication: apply an action in the Earlier actions section.'**
  String get caseEventReviewPublishedMessage;

  /// No description provided for @caseEventReviewApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve event'**
  String get caseEventReviewApprove;

  /// No description provided for @caseEventReviewDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline event'**
  String get caseEventReviewDecline;

  /// No description provided for @caseEventReviewKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep published'**
  String get caseEventReviewKeep;

  /// No description provided for @caseEventReviewApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve the event'**
  String get caseEventReviewApproveTitle;

  /// No description provided for @caseEventReviewApproveDescription.
  ///
  /// In en, this message translates to:
  /// **'The event is published and the Organizer is notified. A rule and a reason are optional.'**
  String get caseEventReviewApproveDescription;

  /// No description provided for @caseEventReviewApproveSubmit.
  ///
  /// In en, this message translates to:
  /// **'Approve event'**
  String get caseEventReviewApproveSubmit;

  /// No description provided for @caseEventReviewDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline the event'**
  String get caseEventReviewDeclineTitle;

  /// No description provided for @caseEventReviewDeclineDescription.
  ///
  /// In en, this message translates to:
  /// **'The event returns to draft and the Organizer is notified. A rule and a reason are required.'**
  String get caseEventReviewDeclineDescription;

  /// No description provided for @caseEventReviewDeclineSubmit.
  ///
  /// In en, this message translates to:
  /// **'Decline event'**
  String get caseEventReviewDeclineSubmit;

  /// No description provided for @caseEventReviewKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the post-publication review'**
  String get caseEventReviewKeepTitle;

  /// No description provided for @caseEventReviewKeepDescription.
  ///
  /// In en, this message translates to:
  /// **'The event stays published and no measure is applied. A rule and a reason are optional.'**
  String get caseEventReviewKeepDescription;

  /// No description provided for @caseEventReviewKeepSubmit.
  ///
  /// In en, this message translates to:
  /// **'Keep published'**
  String get caseEventReviewKeepSubmit;

  /// No description provided for @caseAppealTitle.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get caseAppealTitle;

  /// No description provided for @caseAppealNoText.
  ///
  /// In en, this message translates to:
  /// **'The user wrote no text with the appeal.'**
  String get caseAppealNoText;

  /// No description provided for @caseAppealFactSubject.
  ///
  /// In en, this message translates to:
  /// **'Appealed decision'**
  String get caseAppealFactSubject;

  /// No description provided for @caseAppealFactDecidedBy.
  ///
  /// In en, this message translates to:
  /// **'Decided by'**
  String get caseAppealFactDecidedBy;

  /// No description provided for @caseAppealDecidedByNone.
  ///
  /// In en, this message translates to:
  /// **'No staff member (automated)'**
  String get caseAppealDecidedByNone;

  /// No description provided for @caseAppealFactTarget.
  ///
  /// In en, this message translates to:
  /// **'Target decision time'**
  String get caseAppealFactTarget;

  /// No description provided for @caseAppealFactMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum decision time'**
  String get caseAppealFactMaximum;

  /// No description provided for @caseAppealFactOutcome.
  ///
  /// In en, this message translates to:
  /// **'Appeal outcome'**
  String get caseAppealFactOutcome;

  /// No description provided for @caseAppealSubjectCaseReply.
  ///
  /// In en, this message translates to:
  /// **'Reply to a report'**
  String get caseAppealSubjectCaseReply;

  /// No description provided for @caseAppealSubjectModerationDecision.
  ///
  /// In en, this message translates to:
  /// **'Moderation decision'**
  String get caseAppealSubjectModerationDecision;

  /// No description provided for @caseAppealSubjectAutomatedDecision.
  ///
  /// In en, this message translates to:
  /// **'Automated decision'**
  String get caseAppealSubjectAutomatedDecision;

  /// No description provided for @caseAppealOutcomeUpheld.
  ///
  /// In en, this message translates to:
  /// **'Upheld'**
  String get caseAppealOutcomeUpheld;

  /// No description provided for @caseAppealOutcomeRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get caseAppealOutcomeRejected;

  /// No description provided for @caseAppealOutcomeResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get caseAppealOutcomeResolved;

  /// No description provided for @caseAppealDecideButton.
  ///
  /// In en, this message translates to:
  /// **'Decide appeal'**
  String get caseAppealDecideButton;

  /// No description provided for @caseAppealOpenOriginal.
  ///
  /// In en, this message translates to:
  /// **'Open the original case'**
  String get caseAppealOpenOriginal;

  /// No description provided for @caseAppealDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Decide the appeal'**
  String get caseAppealDialogTitle;

  /// No description provided for @caseAppealDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Upholding reverts the measure at once and the user is told. Rejecting keeps it. The reply is sent to the user.'**
  String get caseAppealDialogDescription;

  /// No description provided for @caseAppealOutcomeGroup.
  ///
  /// In en, this message translates to:
  /// **'Decision on the appeal'**
  String get caseAppealOutcomeGroup;

  /// No description provided for @caseAppealOutcomeUpheldHint.
  ///
  /// In en, this message translates to:
  /// **'The appealed measure is reverted at once.'**
  String get caseAppealOutcomeUpheldHint;

  /// No description provided for @caseAppealOutcomeRejectedHint.
  ///
  /// In en, this message translates to:
  /// **'The appealed measure stays in place.'**
  String get caseAppealOutcomeRejectedHint;

  /// No description provided for @caseAppealReasonHelper.
  ///
  /// In en, this message translates to:
  /// **'The facts you relied on. They are kept with the restore or the lift.'**
  String get caseAppealReasonHelper;

  /// No description provided for @caseAppealReplyHelper.
  ///
  /// In en, this message translates to:
  /// **'The user sees this text in the app. Edit it in the user\'s language.'**
  String get caseAppealReplyHelper;

  /// No description provided for @caseAppealSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send decision'**
  String get caseAppealSubmit;

  /// No description provided for @caseAppealErrorTemplateMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a template.'**
  String get caseAppealErrorTemplateMissing;

  /// No description provided for @caseAppealErrorTextMissing.
  ///
  /// In en, this message translates to:
  /// **'Write the reply text.'**
  String get caseAppealErrorTextMissing;

  /// No description provided for @caseAppealErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The appeal was not decided'**
  String get caseAppealErrorTitle;

  /// No description provided for @caseAppealErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role does not allow deciding appeals.'**
  String get caseAppealErrorForbidden;

  /// No description provided for @caseAppealErrorPause.
  ///
  /// In en, this message translates to:
  /// **'This appeal is of your own decision. It can be decided from {time}, so another moderator or a separate sitting reviews it.'**
  String caseAppealErrorPause(String time);

  /// No description provided for @caseAppealErrorPauseNoTime.
  ///
  /// In en, this message translates to:
  /// **'This appeal is of your own decision. It cannot be decided yet.'**
  String get caseAppealErrorPauseNoTime;

  /// No description provided for @caseAppealErrorNotAnAppeal.
  ///
  /// In en, this message translates to:
  /// **'This case is not an appeal that can be decided now. It was reloaded.'**
  String get caseAppealErrorNotAnAppeal;

  /// No description provided for @caseAppealErrorClosed.
  ///
  /// In en, this message translates to:
  /// **'The appeal is already decided. The case was reloaded.'**
  String get caseAppealErrorClosed;

  /// No description provided for @caseAppealError.
  ///
  /// In en, this message translates to:
  /// **'The appeal could not be decided. Try again.'**
  String get caseAppealError;

  /// No description provided for @caseAppealDecidedUpheld.
  ///
  /// In en, this message translates to:
  /// **'Appeal upheld. The measure was reverted and the user was answered.'**
  String get caseAppealDecidedUpheld;

  /// No description provided for @caseAppealDecidedRejected.
  ///
  /// In en, this message translates to:
  /// **'Appeal rejected. The user was answered.'**
  String get caseAppealDecidedRejected;

  /// No description provided for @caseAutomatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Automated decisions'**
  String get caseAutomatedTitle;

  /// No description provided for @caseAutomatedIntro.
  ///
  /// In en, this message translates to:
  /// **'Measures the system applied to the user from counted reports and invitations. Lifting one takes effect at once.'**
  String get caseAutomatedIntro;

  /// No description provided for @caseAutomatedNoUser.
  ///
  /// In en, this message translates to:
  /// **'The user of this case is not known, so no automated decisions are shown.'**
  String get caseAutomatedNoUser;

  /// No description provided for @caseAutomatedLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading automated decisions'**
  String get caseAutomatedLoading;

  /// No description provided for @caseAutomatedErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The automated decisions could not be loaded'**
  String get caseAutomatedErrorTitle;

  /// No description provided for @caseAutomatedErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'The list is not shown. Try again.'**
  String get caseAutomatedErrorDescription;

  /// No description provided for @caseAutomatedForbidden.
  ///
  /// In en, this message translates to:
  /// **'Automated decisions are not available for your role.'**
  String get caseAutomatedForbidden;

  /// No description provided for @caseAutomatedEmpty.
  ///
  /// In en, this message translates to:
  /// **'The system applied no automated decision to this user.'**
  String get caseAutomatedEmpty;

  /// No description provided for @caseAutomatedListLabel.
  ///
  /// In en, this message translates to:
  /// **'Automated decisions of the user'**
  String get caseAutomatedListLabel;

  /// No description provided for @caseAutomatedTypeApprovalOnlyJoining.
  ///
  /// In en, this message translates to:
  /// **'Approval-only joining'**
  String get caseAutomatedTypeApprovalOnlyJoining;

  /// No description provided for @caseAutomatedTypeInvitationCooldown.
  ///
  /// In en, this message translates to:
  /// **'Invitation cooldown'**
  String get caseAutomatedTypeInvitationCooldown;

  /// No description provided for @caseAutomatedTypeEventAutoHide.
  ///
  /// In en, this message translates to:
  /// **'Event hidden automatically'**
  String get caseAutomatedTypeEventAutoHide;

  /// No description provided for @caseAutomatedLine.
  ///
  /// In en, this message translates to:
  /// **'{type}: {status}'**
  String caseAutomatedLine(String type, String status);

  /// No description provided for @caseAutomatedStatusApplied.
  ///
  /// In en, this message translates to:
  /// **'in effect'**
  String get caseAutomatedStatusApplied;

  /// No description provided for @caseAutomatedStatusLifted.
  ///
  /// In en, this message translates to:
  /// **'lifted'**
  String get caseAutomatedStatusLifted;

  /// No description provided for @caseAutomatedMetricPercent.
  ///
  /// In en, this message translates to:
  /// **'{value} % against a threshold of {threshold} %'**
  String caseAutomatedMetricPercent(int value, int threshold);

  /// No description provided for @caseAutomatedMetricCount.
  ///
  /// In en, this message translates to:
  /// **'{value} against a threshold of {threshold}'**
  String caseAutomatedMetricCount(int value, int threshold);

  /// No description provided for @caseAutomatedEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {time}'**
  String caseAutomatedEnds(String time);

  /// No description provided for @caseAutomatedLiftedByAppeal.
  ///
  /// In en, this message translates to:
  /// **'Lifted {time} after an upheld appeal'**
  String caseAutomatedLiftedByAppeal(String time);

  /// No description provided for @caseAutomatedLiftedByModerator.
  ///
  /// In en, this message translates to:
  /// **'Lifted {time} by a moderator'**
  String caseAutomatedLiftedByModerator(String time);

  /// No description provided for @caseAutomatedLift.
  ///
  /// In en, this message translates to:
  /// **'Lift'**
  String get caseAutomatedLift;

  /// No description provided for @caseAutomatedLiftSemantics.
  ///
  /// In en, this message translates to:
  /// **'Lift {type}'**
  String caseAutomatedLiftSemantics(String type);

  /// No description provided for @caseAutomatedLiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Lift the automated decision'**
  String get caseAutomatedLiftTitle;

  /// No description provided for @caseAutomatedLiftDescription.
  ///
  /// In en, this message translates to:
  /// **'The measure ends at once and the user is notified. A rule and a reason are required.'**
  String get caseAutomatedLiftDescription;

  /// No description provided for @caseAutomatedLiftSubmit.
  ///
  /// In en, this message translates to:
  /// **'Lift decision'**
  String get caseAutomatedLiftSubmit;

  /// No description provided for @caseAutomatedErrorAlreadyLifted.
  ///
  /// In en, this message translates to:
  /// **'This automated decision was already lifted.'**
  String get caseAutomatedErrorAlreadyLifted;

  /// No description provided for @caseAutomatedErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The automated decision was not found.'**
  String get caseAutomatedErrorNotFound;

  /// No description provided for @inviteFileHeading.
  ///
  /// In en, this message translates to:
  /// **'Invitations of {sender}'**
  String inviteFileHeading(String sender);

  /// No description provided for @inviteFileStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get inviteFileStatusOpen;

  /// No description provided for @inviteFileStatusDecided.
  ///
  /// In en, this message translates to:
  /// **'Decided'**
  String get inviteFileStatusDecided;

  /// No description provided for @inviteFileStatusReplied.
  ///
  /// In en, this message translates to:
  /// **'Reporters answered'**
  String get inviteFileStatusReplied;

  /// No description provided for @inviteFileStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get inviteFileStatusClosed;

  /// No description provided for @inviteFileDecisionNoViolation.
  ///
  /// In en, this message translates to:
  /// **'No violation'**
  String get inviteFileDecisionNoViolation;

  /// No description provided for @inviteFileDecisionWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get inviteFileDecisionWarning;

  /// No description provided for @inviteFileDecisionCooldown.
  ///
  /// In en, this message translates to:
  /// **'Invitation cooldown'**
  String get inviteFileDecisionCooldown;

  /// No description provided for @inviteFileSectionOverview.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get inviteFileSectionOverview;

  /// No description provided for @inviteFileFactSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get inviteFileFactSender;

  /// No description provided for @inviteFileFactOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get inviteFileFactOpened;

  /// No description provided for @inviteFileFactReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get inviteFileFactReports;

  /// No description provided for @inviteFileFactNearestDue.
  ///
  /// In en, this message translates to:
  /// **'Nearest legal deadline'**
  String get inviteFileFactNearestDue;

  /// No description provided for @inviteFileFactDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get inviteFileFactDecision;

  /// No description provided for @inviteFileFactDecidedAt.
  ///
  /// In en, this message translates to:
  /// **'Decided'**
  String get inviteFileFactDecidedAt;

  /// No description provided for @inviteFileOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open sender profile'**
  String get inviteFileOpenProfile;

  /// No description provided for @inviteFileSectionHistory.
  ///
  /// In en, this message translates to:
  /// **'Invitation history of the sender'**
  String get inviteFileSectionHistory;

  /// No description provided for @inviteFileFactSentTotal.
  ///
  /// In en, this message translates to:
  /// **'Invitations sent'**
  String get inviteFileFactSentTotal;

  /// No description provided for @inviteFileFactSentMonth.
  ///
  /// In en, this message translates to:
  /// **'Sent in the last 30 days'**
  String get inviteFileFactSentMonth;

  /// No description provided for @inviteFileFactReportedMonth.
  ///
  /// In en, this message translates to:
  /// **'Reported in the last 30 days'**
  String get inviteFileFactReportedMonth;

  /// No description provided for @inviteFileCooldownsLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation cooldowns'**
  String get inviteFileCooldownsLabel;

  /// No description provided for @inviteFileCooldownsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No earlier cooldowns.'**
  String get inviteFileCooldownsEmpty;

  /// No description provided for @inviteFileCooldownLine.
  ///
  /// In en, this message translates to:
  /// **'{source} cooldown ({state})'**
  String inviteFileCooldownLine(String source, String state);

  /// No description provided for @inviteFileCooldownSourceAutomated.
  ///
  /// In en, this message translates to:
  /// **'automatic'**
  String get inviteFileCooldownSourceAutomated;

  /// No description provided for @inviteFileCooldownSourceModerator.
  ///
  /// In en, this message translates to:
  /// **'by a moderator'**
  String get inviteFileCooldownSourceModerator;

  /// No description provided for @inviteFileCooldownActive.
  ///
  /// In en, this message translates to:
  /// **'in effect'**
  String get inviteFileCooldownActive;

  /// No description provided for @inviteFileCooldownEnded.
  ///
  /// In en, this message translates to:
  /// **'ended'**
  String get inviteFileCooldownEnded;

  /// No description provided for @inviteFileCooldownPeriod.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {until}'**
  String inviteFileCooldownPeriod(String from, String until);

  /// No description provided for @inviteFileSectionRestrictions.
  ///
  /// In en, this message translates to:
  /// **'Earlier restrictions'**
  String get inviteFileSectionRestrictions;

  /// No description provided for @inviteFileRestrictionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Earlier restrictions of the sender'**
  String get inviteFileRestrictionsLabel;

  /// No description provided for @inviteFileRestrictionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No earlier restrictions.'**
  String get inviteFileRestrictionsEmpty;

  /// No description provided for @inviteFileSectionReports.
  ///
  /// In en, this message translates to:
  /// **'Reports in this file'**
  String get inviteFileSectionReports;

  /// No description provided for @inviteFileReportsNote.
  ///
  /// In en, this message translates to:
  /// **'One decision answers every reporter. The sender never sees who reported.'**
  String get inviteFileReportsNote;

  /// No description provided for @inviteFileReportsTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Reports of the invitation file'**
  String get inviteFileReportsTableLabel;

  /// No description provided for @inviteFileReportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports in this file'**
  String get inviteFileReportsEmptyTitle;

  /// No description provided for @inviteFileReportsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'The file has no reports.'**
  String get inviteFileReportsEmptyDescription;

  /// No description provided for @inviteFileSectionDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get inviteFileSectionDecision;

  /// No description provided for @inviteFileDecideButton.
  ///
  /// In en, this message translates to:
  /// **'Decide file'**
  String get inviteFileDecideButton;

  /// No description provided for @inviteFileDecisionDecided.
  ///
  /// In en, this message translates to:
  /// **'The file is decided. A new report opens a new file.'**
  String get inviteFileDecisionDecided;

  /// No description provided for @inviteFileDecisionReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Your role can read this file but not decide it.'**
  String get inviteFileDecisionReadOnly;

  /// No description provided for @inviteFileAutomatedTitle.
  ///
  /// In en, this message translates to:
  /// **'The automatic cooldown is already in effect'**
  String get inviteFileAutomatedTitle;

  /// No description provided for @inviteFileAutomatedMessage.
  ///
  /// In en, this message translates to:
  /// **'The third report within 30 days started a cooldown until {until}. \"Invitation cooldown\" confirms it without a second action, and reporters are told only \"Action taken\".'**
  String inviteFileAutomatedMessage(String until);

  /// No description provided for @inviteFileDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Decide invitation file'**
  String get inviteFileDialogTitle;

  /// No description provided for @inviteFileDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'One decision for every report in this file. Every reporter gets the reply, and the sender is not told who reported.'**
  String get inviteFileDialogDescription;

  /// No description provided for @inviteFileDecisionGroup.
  ///
  /// In en, this message translates to:
  /// **'Decision on the file'**
  String get inviteFileDecisionGroup;

  /// No description provided for @inviteFileHintNoViolation.
  ///
  /// In en, this message translates to:
  /// **'Reporters are told that no violation was found. The sender is not notified.'**
  String get inviteFileHintNoViolation;

  /// No description provided for @inviteFileHintWarning.
  ///
  /// In en, this message translates to:
  /// **'The sender gets a warning that names no reporter and no invitation.'**
  String get inviteFileHintWarning;

  /// No description provided for @inviteFileHintCooldown.
  ///
  /// In en, this message translates to:
  /// **'The sender cannot send invitations for the chosen days.'**
  String get inviteFileHintCooldown;

  /// No description provided for @inviteFileDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Cooldown in days'**
  String get inviteFileDaysLabel;

  /// No description provided for @inviteFileDaysHelper.
  ///
  /// In en, this message translates to:
  /// **'From 7 to 30 days.'**
  String get inviteFileDaysHelper;

  /// No description provided for @inviteFileErrorDays.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 7 to 30.'**
  String get inviteFileErrorDays;

  /// No description provided for @inviteFileConfirmAutomated.
  ///
  /// In en, this message translates to:
  /// **'The automatic cooldown stays as it is. No second action is written.'**
  String get inviteFileConfirmAutomated;

  /// No description provided for @inviteFileReasonHelper.
  ///
  /// In en, this message translates to:
  /// **'Facts for the notice to the sender. Name no reporter.'**
  String get inviteFileReasonHelper;

  /// No description provided for @inviteFileTemplateHelper.
  ///
  /// In en, this message translates to:
  /// **'Reporters get this reply. It says only \"Action taken\" or \"No violation found\".'**
  String get inviteFileTemplateHelper;

  /// No description provided for @inviteFileTemplatePreview.
  ///
  /// In en, this message translates to:
  /// **'Reply to every reporter'**
  String get inviteFileTemplatePreview;

  /// No description provided for @inviteFileSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send decision'**
  String get inviteFileSubmit;

  /// No description provided for @inviteFileErrorTemplate.
  ///
  /// In en, this message translates to:
  /// **'Choose a template.'**
  String get inviteFileErrorTemplate;

  /// No description provided for @inviteFileErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The file was not decided'**
  String get inviteFileErrorTitle;

  /// No description provided for @inviteFileErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role does not allow deciding invitation files.'**
  String get inviteFileErrorForbidden;

  /// No description provided for @inviteFileErrorAlreadyDecided.
  ///
  /// In en, this message translates to:
  /// **'This file was already decided. It has been reloaded.'**
  String get inviteFileErrorAlreadyDecided;

  /// No description provided for @inviteFileErrorDuration.
  ///
  /// In en, this message translates to:
  /// **'The cooldown must last from 7 to 30 days.'**
  String get inviteFileErrorDuration;

  /// No description provided for @inviteFileErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The invitation file was not found.'**
  String get inviteFileErrorNotFound;

  /// No description provided for @inviteFileError.
  ///
  /// In en, this message translates to:
  /// **'The decision could not be sent. Try again.'**
  String get inviteFileError;

  /// No description provided for @inviteFileDecidedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Invitation file decided. Every reporter was answered.'**
  String get inviteFileDecidedSnackbar;

  /// No description provided for @inviteFileNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation file not found'**
  String get inviteFileNotFoundTitle;

  /// No description provided for @inviteFileNotFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'The file may have been removed. Go back to the queue.'**
  String get inviteFileNotFoundDescription;

  /// No description provided for @caseActionSuspectedMinorLabel.
  ///
  /// In en, this message translates to:
  /// **'Suspected minor'**
  String get caseActionSuspectedMinorLabel;

  /// No description provided for @caseActionSuspectedMinorHelper.
  ///
  /// In en, this message translates to:
  /// **'Starts a 7-day age check. The user\'s events are unpublished. Unless the user refutes it, the account is deleted and the phone number is flagged for 30 days.'**
  String get caseActionSuspectedMinorHelper;

  /// No description provided for @caseAgeCheckDue.
  ///
  /// In en, this message translates to:
  /// **'Age check until {date}'**
  String caseAgeCheckDue(String date);

  /// No description provided for @caseAgeCheckEffects.
  ///
  /// In en, this message translates to:
  /// **'The user\'s events are unpublished while the check runs. A confirmed minor, or no decision in 7 days, deletes the account and flags the phone number for 30 days.'**
  String get caseAgeCheckEffects;

  /// No description provided for @caseAgeCheckOutcomeRefuted.
  ///
  /// In en, this message translates to:
  /// **'Age check: refuted. The account is restored.'**
  String get caseAgeCheckOutcomeRefuted;

  /// No description provided for @caseAgeCheckOutcomeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Age check: confirmed minor. The account is deleted and the phone number is flagged for 30 days.'**
  String get caseAgeCheckOutcomeConfirmed;

  /// No description provided for @caseAgeCheckOutcomeExpired.
  ///
  /// In en, this message translates to:
  /// **'Age check: no decision by {date}. The account is deleted and the phone number is flagged for 30 days.'**
  String caseAgeCheckOutcomeExpired(String date);

  /// No description provided for @caseAgeCheckButton.
  ///
  /// In en, this message translates to:
  /// **'Record age check'**
  String get caseAgeCheckButton;

  /// No description provided for @caseAgeCheckSemantics.
  ///
  /// In en, this message translates to:
  /// **'Record the age check of: {action}'**
  String caseAgeCheckSemantics(String action);

  /// No description provided for @caseAgeCheckDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Record the age check'**
  String get caseAgeCheckDialogTitle;

  /// No description provided for @caseAgeCheckDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Refuted restores the account. Confirmed minor deletes it and flags the phone number for 30 days.'**
  String get caseAgeCheckDialogDescription;

  /// No description provided for @caseAgeCheckOutcomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get caseAgeCheckOutcomeLabel;

  /// No description provided for @caseAgeCheckOutcomePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose the outcome'**
  String get caseAgeCheckOutcomePlaceholder;

  /// No description provided for @caseAgeCheckRefuted.
  ///
  /// In en, this message translates to:
  /// **'Refuted'**
  String get caseAgeCheckRefuted;

  /// No description provided for @caseAgeCheckConfirmedMinor.
  ///
  /// In en, this message translates to:
  /// **'Confirmed minor'**
  String get caseAgeCheckConfirmedMinor;

  /// No description provided for @caseAgeCheckSubmit.
  ///
  /// In en, this message translates to:
  /// **'Record outcome'**
  String get caseAgeCheckSubmit;

  /// No description provided for @caseAgeCheckRecorded.
  ///
  /// In en, this message translates to:
  /// **'Age check recorded: {outcome}.'**
  String caseAgeCheckRecorded(String outcome);

  /// No description provided for @caseAgeCheckErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The outcome was not recorded'**
  String get caseAgeCheckErrorTitle;

  /// No description provided for @caseAgeCheckError.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get caseAgeCheckError;

  /// No description provided for @caseAgeCheckErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot record an age check.'**
  String get caseAgeCheckErrorForbidden;

  /// No description provided for @caseAgeCheckErrorNotPending.
  ///
  /// In en, this message translates to:
  /// **'This age check was already decided or has ended. The case is reloaded.'**
  String get caseAgeCheckErrorNotPending;

  /// No description provided for @caseAgeCheckErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This suspension was not found.'**
  String get caseAgeCheckErrorNotFound;

  /// No description provided for @caseAgeCheckExpiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get caseAgeCheckExpiredLabel;

  /// No description provided for @queueAgeReviews.
  ///
  /// In en, this message translates to:
  /// **'Age reviews'**
  String get queueAgeReviews;

  /// No description provided for @ageReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Age reviews'**
  String get ageReviewsTitle;

  /// No description provided for @ageReviewsTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Age reviews: retries to register with another date of birth'**
  String get ageReviewsTableLabel;

  /// No description provided for @ageReviewsDescription.
  ///
  /// In en, this message translates to:
  /// **'Retries to register with another date of birth while the identity is flagged. The dates are shown to staff only.'**
  String get ageReviewsDescription;

  /// No description provided for @ageReviewsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ageReviewsFilterAll;

  /// No description provided for @ageReviewStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ageReviewStatusOpen;

  /// No description provided for @ageReviewStatusRefused.
  ///
  /// In en, this message translates to:
  /// **'Refusal kept'**
  String get ageReviewStatusRefused;

  /// No description provided for @ageReviewStatusAllowed.
  ///
  /// In en, this message translates to:
  /// **'Registration allowed'**
  String get ageReviewStatusAllowed;

  /// No description provided for @ageReviewsColumnAttempted.
  ///
  /// In en, this message translates to:
  /// **'New date of birth'**
  String get ageReviewsColumnAttempted;

  /// No description provided for @ageReviewsColumnFirst.
  ///
  /// In en, this message translates to:
  /// **'First date of birth'**
  String get ageReviewsColumnFirst;

  /// No description provided for @ageReviewsColumnReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get ageReviewsColumnReceived;

  /// No description provided for @ageReviewsColumnFlaggedUntil.
  ///
  /// In en, this message translates to:
  /// **'Flagged until'**
  String get ageReviewsColumnFlaggedUntil;

  /// No description provided for @ageReviewsColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get ageReviewsColumnStatus;

  /// No description provided for @ageReviewsColumnDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get ageReviewsColumnDecision;

  /// No description provided for @ageReviewsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No age reviews'**
  String get ageReviewsEmptyTitle;

  /// No description provided for @ageReviewsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Nobody has retried to register with another date of birth.'**
  String get ageReviewsEmptyDescription;

  /// No description provided for @ageReviewsEmptyFilteredDescription.
  ///
  /// In en, this message translates to:
  /// **'No review has this status.'**
  String get ageReviewsEmptyFilteredDescription;

  /// No description provided for @ageReviewsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Age reviews did not load'**
  String get ageReviewsErrorTitle;

  /// No description provided for @ageReviewsErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get ageReviewsErrorDescription;

  /// No description provided for @ageReviewsDateErased.
  ///
  /// In en, this message translates to:
  /// **'Erased'**
  String get ageReviewsDateErased;

  /// No description provided for @ageReviewDecidedBy.
  ///
  /// In en, this message translates to:
  /// **'{name}, {date}: {note}'**
  String ageReviewDecidedBy(String name, String date, String note);

  /// No description provided for @ageReviewKeepRefusal.
  ///
  /// In en, this message translates to:
  /// **'Keep refusal'**
  String get ageReviewKeepRefusal;

  /// No description provided for @ageReviewAllowRegistration.
  ///
  /// In en, this message translates to:
  /// **'Allow registration'**
  String get ageReviewAllowRegistration;

  /// No description provided for @ageReviewKeepSemantics.
  ///
  /// In en, this message translates to:
  /// **'Keep the refusal for the attempt received {date}'**
  String ageReviewKeepSemantics(String date);

  /// No description provided for @ageReviewAllowSemantics.
  ///
  /// In en, this message translates to:
  /// **'Allow registration for the attempt received {date}'**
  String ageReviewAllowSemantics(String date);

  /// No description provided for @ageReviewKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the refusal'**
  String get ageReviewKeepTitle;

  /// No description provided for @ageReviewKeepDescription.
  ///
  /// In en, this message translates to:
  /// **'The 30-day flag on the identity stays. The decision is saved with your note and cannot be changed.'**
  String get ageReviewKeepDescription;

  /// No description provided for @ageReviewAllowTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow registration'**
  String get ageReviewAllowTitle;

  /// No description provided for @ageReviewAllowDescription.
  ///
  /// In en, this message translates to:
  /// **'The flag on the identity is lifted and the person may register again. The decision is saved with your note and cannot be changed.'**
  String get ageReviewAllowDescription;

  /// No description provided for @ageReviewNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get ageReviewNoteLabel;

  /// No description provided for @ageReviewNoteHelper.
  ///
  /// In en, this message translates to:
  /// **'Why you decided this. 5 to 500 characters.'**
  String get ageReviewNoteHelper;

  /// No description provided for @ageReviewNoteError.
  ///
  /// In en, this message translates to:
  /// **'Write a note of 5 to 500 characters.'**
  String get ageReviewNoteError;

  /// No description provided for @ageReviewErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The decision was not saved'**
  String get ageReviewErrorTitle;

  /// No description provided for @ageReviewError.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get ageReviewError;

  /// No description provided for @ageReviewErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot decide age reviews.'**
  String get ageReviewErrorForbidden;

  /// No description provided for @ageReviewErrorAlreadyDecided.
  ///
  /// In en, this message translates to:
  /// **'This review was already decided. The list is reloaded.'**
  String get ageReviewErrorAlreadyDecided;

  /// No description provided for @ageReviewErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This review was not found. The list is reloaded.'**
  String get ageReviewErrorNotFound;

  /// No description provided for @ageReviewDecidedKept.
  ///
  /// In en, this message translates to:
  /// **'Refusal kept.'**
  String get ageReviewDecidedKept;

  /// No description provided for @ageReviewDecidedAllowed.
  ///
  /// In en, this message translates to:
  /// **'Registration allowed.'**
  String get ageReviewDecidedAllowed;

  /// No description provided for @queueRegisterCase.
  ///
  /// In en, this message translates to:
  /// **'Register a case'**
  String get queueRegisterCase;

  /// No description provided for @registerCaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Register a case'**
  String get registerCaseTitle;

  /// No description provided for @registerCaseDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a complaint a guest sent by e-mail, or something you found yourself. The case enters the queue with its legal deadline.'**
  String get registerCaseDescription;

  /// No description provided for @registerCaseSubmit.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerCaseSubmit;

  /// No description provided for @registerCaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get registerCaseConfirm;

  /// No description provided for @registerCaseKindGroup.
  ///
  /// In en, this message translates to:
  /// **'Kind of case'**
  String get registerCaseKindGroup;

  /// No description provided for @registerCaseKindGuest.
  ///
  /// In en, this message translates to:
  /// **'E-mail complaint from a guest'**
  String get registerCaseKindGuest;

  /// No description provided for @registerCaseKindGuestHint.
  ///
  /// In en, this message translates to:
  /// **'The 20-day deadline counts from the time the e-mail arrived.'**
  String get registerCaseKindGuestHint;

  /// No description provided for @registerCaseKindStaff.
  ///
  /// In en, this message translates to:
  /// **'Found by staff'**
  String get registerCaseKindStaff;

  /// No description provided for @registerCaseKindStaffHint.
  ///
  /// In en, this message translates to:
  /// **'For example a suspected minor. No reply goes to a reporter.'**
  String get registerCaseKindStaffHint;

  /// No description provided for @registerCaseStaffNote.
  ///
  /// In en, this message translates to:
  /// **'The case is received now and has no reporter, so no reply is sent.'**
  String get registerCaseStaffNote;

  /// No description provided for @registerCaseEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Guest\'s e-mail address'**
  String get registerCaseEmailLabel;

  /// No description provided for @registerCaseEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'The address the complaint came from.'**
  String get registerCaseEmailHelper;

  /// No description provided for @registerCaseErrorEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail address.'**
  String get registerCaseErrorEmail;

  /// No description provided for @registerCaseReceivedDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date received'**
  String get registerCaseReceivedDateLabel;

  /// No description provided for @registerCaseReceivedTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time received'**
  String get registerCaseReceivedTimeLabel;

  /// No description provided for @registerCaseReceivedHelper.
  ///
  /// In en, this message translates to:
  /// **'When the e-mail arrived. Not in the future.'**
  String get registerCaseReceivedHelper;

  /// No description provided for @registerCaseErrorReceivedAt.
  ///
  /// In en, this message translates to:
  /// **'The time received cannot be in the future.'**
  String get registerCaseErrorReceivedAt;

  /// No description provided for @registerCaseTargetTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get registerCaseTargetTypeLabel;

  /// No description provided for @registerCaseTargetIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Target ID'**
  String get registerCaseTargetIdLabel;

  /// No description provided for @registerCaseTargetIdHelper.
  ///
  /// In en, this message translates to:
  /// **'The identifier of the event, profile, photo, message or invitation.'**
  String get registerCaseTargetIdHelper;

  /// No description provided for @registerCaseErrorTargetId.
  ///
  /// In en, this message translates to:
  /// **'Enter the ID of the target (a UUID).'**
  String get registerCaseErrorTargetId;

  /// No description provided for @registerCaseErrorTargetNotFound.
  ///
  /// In en, this message translates to:
  /// **'This target was not found.'**
  String get registerCaseErrorTargetNotFound;

  /// No description provided for @registerCaseCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get registerCaseCategoryLabel;

  /// No description provided for @registerCaseCategoryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get registerCaseCategoryPlaceholder;

  /// No description provided for @registerCaseCategoryHelper.
  ///
  /// In en, this message translates to:
  /// **'One of the report categories R1 to R17.'**
  String get registerCaseCategoryHelper;

  /// No description provided for @registerCaseErrorCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get registerCaseErrorCategory;

  /// No description provided for @registerCaseErrorCategoryNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This category cannot be used for this case.'**
  String get registerCaseErrorCategoryNotAllowed;

  /// No description provided for @registerCaseDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get registerCaseDescriptionLabel;

  /// No description provided for @registerCaseDescriptionHelper.
  ///
  /// In en, this message translates to:
  /// **'What the guest wrote or what you found.'**
  String get registerCaseDescriptionHelper;

  /// No description provided for @registerCaseErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Write {min} to {max} characters.'**
  String registerCaseErrorDescription(int min, int max);

  /// No description provided for @registerCaseErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The case was not registered'**
  String get registerCaseErrorTitle;

  /// No description provided for @registerCaseError.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get registerCaseError;

  /// No description provided for @registerCaseErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot register cases.'**
  String get registerCaseErrorForbidden;

  /// No description provided for @registerCaseErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Review the e-mail address, the time received and the description.'**
  String get registerCaseErrorInvalid;

  /// No description provided for @registerCaseRegistered.
  ///
  /// In en, this message translates to:
  /// **'Case {number} registered. Legal deadline: {due}.'**
  String registerCaseRegistered(String number, String due);

  /// No description provided for @casePoliceSection.
  ///
  /// In en, this message translates to:
  /// **'Police report'**
  String get casePoliceSection;

  /// No description provided for @casePoliceLabel.
  ///
  /// In en, this message translates to:
  /// **'Police reports of this case'**
  String get casePoliceLabel;

  /// No description provided for @casePoliceNone.
  ///
  /// In en, this message translates to:
  /// **'No police report is recorded for this case.'**
  String get casePoliceNone;

  /// No description provided for @casePoliceImmutable.
  ///
  /// In en, this message translates to:
  /// **'Records cannot be edited or deleted.'**
  String get casePoliceImmutable;

  /// No description provided for @casePoliceRecordButton.
  ///
  /// In en, this message translates to:
  /// **'Record police report'**
  String get casePoliceRecordButton;

  /// No description provided for @casePoliceEntry.
  ///
  /// In en, this message translates to:
  /// **'Report {reference}'**
  String casePoliceEntry(String reference);

  /// No description provided for @casePoliceReportedAt.
  ///
  /// In en, this message translates to:
  /// **'Reported to the police {time}'**
  String casePoliceReportedAt(String time);

  /// No description provided for @casePoliceNote.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String casePoliceNote(String note);

  /// No description provided for @casePoliceDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Record a police report'**
  String get casePoliceDialogTitle;

  /// No description provided for @casePoliceDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'For a reliably known crime listed in Criminal Code art. 434: a prepared or committed grave crime against a minor\'s sexual inviolability, an especially grave crime or a prepared terrorist act. The report is made outside the admin panel without delay; record its reference and time here. The record cannot be edited or deleted.'**
  String get casePoliceDialogDescription;

  /// No description provided for @casePoliceRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Report reference'**
  String get casePoliceRefLabel;

  /// No description provided for @casePoliceRefHelper.
  ///
  /// In en, this message translates to:
  /// **'The number or reference the police gave. Up to 200 characters.'**
  String get casePoliceRefHelper;

  /// No description provided for @casePoliceErrorRef.
  ///
  /// In en, this message translates to:
  /// **'Enter the reference, up to 200 characters.'**
  String get casePoliceErrorRef;

  /// No description provided for @casePoliceDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date reported'**
  String get casePoliceDateLabel;

  /// No description provided for @casePoliceTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time reported'**
  String get casePoliceTimeLabel;

  /// No description provided for @casePoliceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get casePoliceConfirm;

  /// No description provided for @casePoliceErrorReportedAt.
  ///
  /// In en, this message translates to:
  /// **'The time reported cannot be in the future.'**
  String get casePoliceErrorReportedAt;

  /// No description provided for @casePoliceNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get casePoliceNoteLabel;

  /// No description provided for @casePoliceNoteHelper.
  ///
  /// In en, this message translates to:
  /// **'Up to 1000 characters.'**
  String get casePoliceNoteHelper;

  /// No description provided for @casePoliceErrorNote.
  ///
  /// In en, this message translates to:
  /// **'The note is longer than 1000 characters.'**
  String get casePoliceErrorNote;

  /// No description provided for @casePoliceSubmit.
  ///
  /// In en, this message translates to:
  /// **'Record report'**
  String get casePoliceSubmit;

  /// No description provided for @casePoliceErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The report was not recorded'**
  String get casePoliceErrorTitle;

  /// No description provided for @casePoliceError.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get casePoliceError;

  /// No description provided for @casePoliceErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot record police reports.'**
  String get casePoliceErrorForbidden;

  /// No description provided for @casePoliceErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This case was not found.'**
  String get casePoliceErrorNotFound;

  /// No description provided for @casePoliceErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Review the reference, the time reported and the note.'**
  String get casePoliceErrorInvalid;

  /// No description provided for @casePoliceRecorded.
  ///
  /// In en, this message translates to:
  /// **'Police report recorded.'**
  String get casePoliceRecorded;

  /// No description provided for @staffAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get staffAlertsTitle;

  /// No description provided for @staffAlertsTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff alerts: deadlines, user-count warning, incidents and emergency admin activity'**
  String get staffAlertsTableLabel;

  /// No description provided for @staffAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Deadline alerts at 80 %, the user-count early warning, incident countdowns and emergency admin activity, newest first.'**
  String get staffAlertsDescription;

  /// No description provided for @staffAlertsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get staffAlertsFilterAll;

  /// No description provided for @staffAlertsFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread ({count})'**
  String staffAlertsFilterUnread(int count);

  /// No description provided for @staffAlertsColumnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get staffAlertsColumnType;

  /// No description provided for @staffAlertsColumnAlert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get staffAlertsColumnAlert;

  /// No description provided for @staffAlertsColumnReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get staffAlertsColumnReceived;

  /// No description provided for @staffAlertsColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get staffAlertsColumnStatus;

  /// No description provided for @staffAlertsColumnActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get staffAlertsColumnActions;

  /// No description provided for @staffAlertUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get staffAlertUnread;

  /// No description provided for @staffAlertRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get staffAlertRead;

  /// No description provided for @staffAlertsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No alerts'**
  String get staffAlertsEmptyTitle;

  /// No description provided for @staffAlertsEmptyUnreadTitle.
  ///
  /// In en, this message translates to:
  /// **'No unread alerts'**
  String get staffAlertsEmptyUnreadTitle;

  /// No description provided for @staffAlertsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Alerts about deadlines and incidents appear here.'**
  String get staffAlertsEmptyDescription;

  /// No description provided for @staffAlertsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts did not load'**
  String get staffAlertsErrorTitle;

  /// No description provided for @staffAlertsErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get staffAlertsErrorDescription;

  /// No description provided for @staffAlertTypeCaseDeadline80.
  ///
  /// In en, this message translates to:
  /// **'Case at 80 % of its deadline'**
  String get staffAlertTypeCaseDeadline80;

  /// No description provided for @staffAlertTypeCaseOverdue.
  ///
  /// In en, this message translates to:
  /// **'Case overdue'**
  String get staffAlertTypeCaseOverdue;

  /// No description provided for @staffAlertTypeEmergencyAdminActivity.
  ///
  /// In en, this message translates to:
  /// **'Emergency admin activity'**
  String get staffAlertTypeEmergencyAdminActivity;

  /// No description provided for @staffAlertTypeDailyUsersThreshold.
  ///
  /// In en, this message translates to:
  /// **'User-count warning'**
  String get staffAlertTypeDailyUsersThreshold;

  /// No description provided for @staffAlertTypeIncidentRegistered.
  ///
  /// In en, this message translates to:
  /// **'Incident registered'**
  String get staffAlertTypeIncidentRegistered;

  /// No description provided for @staffAlertTypeIncidentDeadline75.
  ///
  /// In en, this message translates to:
  /// **'Incident at 75 % of its deadline'**
  String get staffAlertTypeIncidentDeadline75;

  /// No description provided for @staffAlertTypeIncidentOverdue.
  ///
  /// In en, this message translates to:
  /// **'Incident overdue'**
  String get staffAlertTypeIncidentOverdue;

  /// No description provided for @staffAlertTypeDeletionDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Deletion due soon'**
  String get staffAlertTypeDeletionDueSoon;

  /// No description provided for @staffAlertTypeStaffAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'Staff account locked'**
  String get staffAlertTypeStaffAccountLocked;

  /// No description provided for @staffAlertTypeAgeReviewQueued.
  ///
  /// In en, this message translates to:
  /// **'Age review waiting'**
  String get staffAlertTypeAgeReviewQueued;

  /// No description provided for @staffAlertTypeAuditChainMismatch.
  ///
  /// In en, this message translates to:
  /// **'Audit log check failed'**
  String get staffAlertTypeAuditChainMismatch;

  /// No description provided for @staffAlertTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get staffAlertTypeUnknown;

  /// No description provided for @staffAlertOpenCase.
  ///
  /// In en, this message translates to:
  /// **'Open case'**
  String get staffAlertOpenCase;

  /// No description provided for @staffAlertOpenCaseGroup.
  ///
  /// In en, this message translates to:
  /// **'Open case group'**
  String get staffAlertOpenCaseGroup;

  /// No description provided for @staffAlertOpenIncident.
  ///
  /// In en, this message translates to:
  /// **'Open incident'**
  String get staffAlertOpenIncident;

  /// No description provided for @staffAlertOpenUser.
  ///
  /// In en, this message translates to:
  /// **'Open user'**
  String get staffAlertOpenUser;

  /// No description provided for @staffAlertOpenUserCount.
  ///
  /// In en, this message translates to:
  /// **'Open user count'**
  String get staffAlertOpenUserCount;

  /// No description provided for @staffAlertOpenAgeReviews.
  ///
  /// In en, this message translates to:
  /// **'Open age reviews'**
  String get staffAlertOpenAgeReviews;

  /// No description provided for @staffAlertOpenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open the alert: {title}'**
  String staffAlertOpenSemantics(String title);

  /// No description provided for @staffAlertMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get staffAlertMarkRead;

  /// No description provided for @staffAlertMarkReadSemantics.
  ///
  /// In en, this message translates to:
  /// **'Mark as read: {title}'**
  String staffAlertMarkReadSemantics(String title);

  /// No description provided for @staffAlertErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot open alerts.'**
  String get staffAlertErrorForbidden;

  /// No description provided for @staffAlertErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This alert was not found.'**
  String get staffAlertErrorNotFound;

  /// No description provided for @staffAlertError.
  ///
  /// In en, this message translates to:
  /// **'The alert could not be marked as read. Try again.'**
  String get staffAlertError;

  /// No description provided for @queueStaffAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get queueStaffAlerts;

  /// No description provided for @queueStopWords.
  ///
  /// In en, this message translates to:
  /// **'Stop words'**
  String get queueStopWords;

  /// No description provided for @stopWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop words'**
  String get stopWordsTitle;

  /// No description provided for @stopWordsTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop words: terms that screen events before publication'**
  String get stopWordsTableLabel;

  /// No description provided for @stopWordsDescription.
  ///
  /// In en, this message translates to:
  /// **'Terms in Kazakh, Russian and English that screen events before publication. A clear match refuses publication citing rule P19; an ambiguous match sends the event to review.'**
  String get stopWordsDescription;

  /// No description provided for @stopWordsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get stopWordsFilterAll;

  /// No description provided for @stopWordsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a term'**
  String get stopWordsAdd;

  /// No description provided for @stopWordsColumnTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get stopWordsColumnTerm;

  /// No description provided for @stopWordsColumnLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get stopWordsColumnLanguage;

  /// No description provided for @stopWordsColumnSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get stopWordsColumnSeverity;

  /// No description provided for @stopWordsColumnAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get stopWordsColumnAdded;

  /// No description provided for @stopWordsColumnUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get stopWordsColumnUpdated;

  /// No description provided for @stopWordsColumnActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get stopWordsColumnActions;

  /// No description provided for @stopWordActionsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Actions for the term {term}'**
  String stopWordActionsSemantics(String term);

  /// No description provided for @stopWordsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No stop words'**
  String get stopWordsEmptyTitle;

  /// No description provided for @stopWordsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'No term matches these filters.'**
  String get stopWordsEmptyDescription;

  /// No description provided for @stopWordsEmptyUnfilteredDescription.
  ///
  /// In en, this message translates to:
  /// **'The list has no terms yet.'**
  String get stopWordsEmptyUnfilteredDescription;

  /// No description provided for @stopWordsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop words did not load'**
  String get stopWordsErrorTitle;

  /// No description provided for @stopWordsErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get stopWordsErrorDescription;

  /// No description provided for @stopWordLanguageKk.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get stopWordLanguageKk;

  /// No description provided for @stopWordLanguageRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get stopWordLanguageRu;

  /// No description provided for @stopWordLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get stopWordLanguageEn;

  /// No description provided for @stopWordSeverityClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get stopWordSeverityClear;

  /// No description provided for @stopWordSeverityAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Ambiguous'**
  String get stopWordSeverityAmbiguous;

  /// No description provided for @stopWordSeverityClearHint.
  ///
  /// In en, this message translates to:
  /// **'A match refuses publication citing rule P19.'**
  String get stopWordSeverityClearHint;

  /// No description provided for @stopWordSeverityAmbiguousHint.
  ///
  /// In en, this message translates to:
  /// **'A match sends the event to review.'**
  String get stopWordSeverityAmbiguousHint;

  /// No description provided for @stopWordDateBy.
  ///
  /// In en, this message translates to:
  /// **'{date}, {name}'**
  String stopWordDateBy(String date, String name);

  /// No description provided for @stopWordTermLabel.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get stopWordTermLabel;

  /// No description provided for @stopWordTermHelper.
  ///
  /// In en, this message translates to:
  /// **'1 to 100 characters.'**
  String get stopWordTermHelper;

  /// No description provided for @stopWordTermError.
  ///
  /// In en, this message translates to:
  /// **'Write a term of 1 to 100 characters.'**
  String get stopWordTermError;

  /// No description provided for @stopWordLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get stopWordLanguageLabel;

  /// No description provided for @stopWordSeverityLabel.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get stopWordSeverityLabel;

  /// No description provided for @stopWordAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a stop word'**
  String get stopWordAddTitle;

  /// No description provided for @stopWordAddDescription.
  ///
  /// In en, this message translates to:
  /// **'A clear match refuses publication citing rule P19. An ambiguous match sends the event to review. The change is saved with your name.'**
  String get stopWordAddDescription;

  /// No description provided for @stopWordAddSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get stopWordAddSubmit;

  /// No description provided for @stopWordAdded.
  ///
  /// In en, this message translates to:
  /// **'Stop word added.'**
  String get stopWordAdded;

  /// No description provided for @stopWordEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get stopWordEdit;

  /// No description provided for @stopWordEditSemantics.
  ///
  /// In en, this message translates to:
  /// **'Edit the term {term}'**
  String stopWordEditSemantics(String term);

  /// No description provided for @stopWordEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit a stop word'**
  String get stopWordEditTitle;

  /// No description provided for @stopWordEditDescription.
  ///
  /// In en, this message translates to:
  /// **'Change the term or its severity, for example when a legitimate text matched. The language stays the same. The change is saved with your name.'**
  String get stopWordEditDescription;

  /// No description provided for @stopWordEditSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get stopWordEditSubmit;

  /// No description provided for @stopWordEditUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Change the term or the severity first.'**
  String get stopWordEditUnchanged;

  /// No description provided for @stopWordSaved.
  ///
  /// In en, this message translates to:
  /// **'Stop word saved.'**
  String get stopWordSaved;

  /// No description provided for @stopWordReasonOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get stopWordReasonOptionalLabel;

  /// No description provided for @stopWordReasonOptionalHelper.
  ///
  /// In en, this message translates to:
  /// **'Why you change it. 5 to 1000 characters.'**
  String get stopWordReasonOptionalHelper;

  /// No description provided for @stopWordReasonOptionalError.
  ///
  /// In en, this message translates to:
  /// **'Write a reason of 5 to 1000 characters or leave it empty.'**
  String get stopWordReasonOptionalError;

  /// No description provided for @stopWordRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get stopWordRemove;

  /// No description provided for @stopWordRemoveSemantics.
  ///
  /// In en, this message translates to:
  /// **'Remove the term {term}'**
  String stopWordRemoveSemantics(String term);

  /// No description provided for @stopWordRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from screening'**
  String get stopWordRemoveTitle;

  /// No description provided for @stopWordRemoveDescription.
  ///
  /// In en, this message translates to:
  /// **'Screening stops using the term \"{term}\". The removal is saved with your reason and cannot be edited or deleted.'**
  String stopWordRemoveDescription(String term);

  /// No description provided for @stopWordRemoveSubmit.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get stopWordRemoveSubmit;

  /// No description provided for @stopWordReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get stopWordReasonLabel;

  /// No description provided for @stopWordReasonHelper.
  ///
  /// In en, this message translates to:
  /// **'Why you remove it. 5 to 1000 characters.'**
  String get stopWordReasonHelper;

  /// No description provided for @stopWordReasonError.
  ///
  /// In en, this message translates to:
  /// **'Write a reason of 5 to 1000 characters.'**
  String get stopWordReasonError;

  /// No description provided for @stopWordRemoved.
  ///
  /// In en, this message translates to:
  /// **'Term removed.'**
  String get stopWordRemoved;

  /// No description provided for @stopWordErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The change was not saved'**
  String get stopWordErrorTitle;

  /// No description provided for @stopWordError.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get stopWordError;

  /// No description provided for @stopWordErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot change the stop words.'**
  String get stopWordErrorForbidden;

  /// No description provided for @stopWordErrorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This term is already on the list for this language.'**
  String get stopWordErrorDuplicate;

  /// No description provided for @stopWordErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This term was not found. The list is reloaded.'**
  String get stopWordErrorNotFound;

  /// No description provided for @stopWordErrorArchived.
  ///
  /// In en, this message translates to:
  /// **'This term was already removed. The list is reloaded.'**
  String get stopWordErrorArchived;

  /// No description provided for @webPushPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Get deadline alerts in your browser'**
  String get webPushPromptTitle;

  /// No description provided for @webPushPromptDescription.
  ///
  /// In en, this message translates to:
  /// **'When a case reaches 80 % of its legal deadline, you get an e-mail and a browser notification, even when this tab is not in front of you. Your browser will ask for permission next.'**
  String get webPushPromptDescription;

  /// No description provided for @webPushAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get webPushAllow;

  /// No description provided for @webPushNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get webPushNotNow;

  /// No description provided for @webPushOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Browser notifications are off'**
  String get webPushOffTitle;

  /// No description provided for @webPushOffUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This browser cannot show push notifications. The alerts below and the badge in the sidebar still work, and the 80 % alert is also sent by e-mail.'**
  String get webPushOffUnsupported;

  /// No description provided for @webPushOffDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this site. To turn them on, open the site settings of your browser (the icon next to the address), allow notifications for this site and reload the page.'**
  String get webPushOffDenied;

  /// No description provided for @webPushOffDismissed.
  ///
  /// In en, this message translates to:
  /// **'Turn them on to get an alert when a case reaches 80 % of its deadline while this tab is in the background.'**
  String get webPushOffDismissed;

  /// No description provided for @webPushOffFailed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are allowed, but this browser could not be registered for them. The alerts below and the badge still work.'**
  String get webPushOffFailed;

  /// No description provided for @webPushTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get webPushTryAgain;

  /// No description provided for @userActionCaseDescription.
  ///
  /// In en, this message translates to:
  /// **'Opened by staff from the user profile to apply a moderation action.'**
  String get userActionCaseDescription;

  /// Error of the case registration and police report dialogs when the date or the time field is empty or cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Enter the date and time.'**
  String get moderationErrorDateTimeRequired;

  /// No description provided for @caseDeadlineWasDue.
  ///
  /// In en, this message translates to:
  /// **'Was due'**
  String get caseDeadlineWasDue;

  /// No description provided for @caseReporterNone.
  ///
  /// In en, this message translates to:
  /// **'No reporter'**
  String get caseReporterNone;

  /// No description provided for @caseReporterStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get caseReporterStaff;

  /// No description provided for @caseSectionStaffReport.
  ///
  /// In en, this message translates to:
  /// **'Found by staff'**
  String get caseSectionStaffReport;

  /// No description provided for @caseFactRegisteredBy.
  ///
  /// In en, this message translates to:
  /// **'Registered by'**
  String get caseFactRegisteredBy;

  /// No description provided for @inviteFilePreviewCaseNumber.
  ///
  /// In en, this message translates to:
  /// **'[reporter\'s case number]'**
  String get inviteFilePreviewCaseNumber;

  /// No description provided for @moderationBackToQueue.
  ///
  /// In en, this message translates to:
  /// **'Back to the queue'**
  String get moderationBackToQueue;

  /// No description provided for @queueCaseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Case number, for example KZ-2026-000002'**
  String get queueCaseSearchHint;

  /// No description provided for @queueCaseSearchSubmit.
  ///
  /// In en, this message translates to:
  /// **'Open case'**
  String get queueCaseSearchSubmit;

  /// No description provided for @queueCaseNotFound.
  ///
  /// In en, this message translates to:
  /// **'No case has this number.'**
  String get queueCaseNotFound;

  /// No description provided for @caseAppealFactAction.
  ///
  /// In en, this message translates to:
  /// **'Appealed action'**
  String get caseAppealFactAction;

  /// No description provided for @caseAppealFactRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get caseAppealFactRule;

  /// No description provided for @caseAppealFactReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get caseAppealFactReason;

  /// No description provided for @caseAppealFactActionDate.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get caseAppealFactActionDate;

  /// No description provided for @caseAppealActionError.
  ///
  /// In en, this message translates to:
  /// **'The appealed decision could not be loaded'**
  String get caseAppealActionError;

  /// No description provided for @caseAppealActionLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the appealed decision'**
  String get caseAppealActionLoading;

  /// No description provided for @userActionNotApplied.
  ///
  /// In en, this message translates to:
  /// **'The case was registered, but the action was not applied. {reason}'**
  String userActionNotApplied(String reason);

  /// No description provided for @caseReplyTextNumberHelper.
  ///
  /// In en, this message translates to:
  /// **'{placeholder} is replaced with each reporter’s own case number.'**
  String caseReplyTextNumberHelper(String placeholder);

  /// No description provided for @caseEventReasonPostReviewFlagged.
  ///
  /// In en, this message translates to:
  /// **'Published automatically, flagged for review'**
  String get caseEventReasonPostReviewFlagged;

  /// No description provided for @caseEventReasonStopWordMatch.
  ///
  /// In en, this message translates to:
  /// **'Stop-word match'**
  String get caseEventReasonStopWordMatch;

  /// No description provided for @caseDeadlineClosed.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get caseDeadlineClosed;

  /// No description provided for @inviteFileDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation file {id}'**
  String inviteFileDocumentTitle(String id);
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
