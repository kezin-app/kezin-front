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
