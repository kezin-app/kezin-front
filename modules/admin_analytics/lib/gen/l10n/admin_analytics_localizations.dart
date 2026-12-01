// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'admin_analytics_localizations_en.dart';
import 'admin_analytics_localizations_kk.dart';
import 'admin_analytics_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AdminAnalyticsLocalizations
/// returned by `AdminAnalyticsLocalizations.of(context)`.
///
/// Applications need to include `AdminAnalyticsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/admin_analytics_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AdminAnalyticsLocalizations.localizationsDelegates,
///   supportedLocales: AdminAnalyticsLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AdminAnalyticsLocalizations.supportedLocales
/// property.
abstract class AdminAnalyticsLocalizations {
  AdminAnalyticsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AdminAnalyticsLocalizations of(BuildContext context) {
    return Localizations.of<AdminAnalyticsLocalizations>(
      context,
      AdminAnalyticsLocalizations,
    )!;
  }

  static const LocalizationsDelegate<AdminAnalyticsLocalizations> delegate =
      _AdminAnalyticsLocalizationsDelegate();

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

  /// No description provided for @analyticsTabsLabel.
  ///
  /// In en, this message translates to:
  /// **'Sections of the metrics'**
  String get analyticsTabsLabel;

  /// No description provided for @analyticsTabMetrics.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get analyticsTabMetrics;

  /// No description provided for @analyticsTabFunnel.
  ///
  /// In en, this message translates to:
  /// **'Funnel'**
  String get analyticsTabFunnel;

  /// No description provided for @analyticsTabUserCounts.
  ///
  /// In en, this message translates to:
  /// **'Users from Kazakhstan'**
  String get analyticsTabUserCounts;

  /// No description provided for @analyticsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get analyticsRefresh;

  /// No description provided for @analyticsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get analyticsRetry;

  /// No description provided for @analyticsPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get analyticsPeriodLabel;

  /// No description provided for @analyticsPeriodApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get analyticsPeriodApply;

  /// No description provided for @analyticsPeriodCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get analyticsPeriodCancel;

  /// No description provided for @analyticsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get analyticsFilterAll;

  /// No description provided for @analyticsFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get analyticsFilterCategory;

  /// No description provided for @analyticsFilterPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get analyticsFilterPlatform;

  /// No description provided for @analyticsFilterEventType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get analyticsFilterEventType;

  /// No description provided for @analyticsEventTypePublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get analyticsEventTypePublic;

  /// No description provided for @analyticsEventTypePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get analyticsEventTypePrivate;

  /// No description provided for @analyticsPlatformIos.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get analyticsPlatformIos;

  /// No description provided for @analyticsPlatformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get analyticsPlatformAndroid;

  /// No description provided for @analyticsPlatformWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get analyticsPlatformWeb;

  /// No description provided for @analyticsNone.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get analyticsNone;

  /// No description provided for @analyticsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'n/a'**
  String get analyticsNotAvailable;

  /// No description provided for @analyticsPercent.
  ///
  /// In en, this message translates to:
  /// **'{value} %'**
  String analyticsPercent(int value);

  /// No description provided for @analyticsPagination.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String analyticsPagination(int page, int total);

  /// No description provided for @analyticsColumnDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get analyticsColumnDay;

  /// No description provided for @analyticsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose another period or other filters.'**
  String get analyticsEmptyDescription;

  /// No description provided for @analyticsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The figures did not load'**
  String get analyticsErrorTitle;

  /// No description provided for @analyticsErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'Try again in a moment.'**
  String get analyticsErrorDescription;

  /// No description provided for @analyticsErrorRange.
  ///
  /// In en, this message translates to:
  /// **'The period is not valid. Choose a start date that is not after the end date, with at most 400 days between them.'**
  String get analyticsErrorRange;

  /// No description provided for @analyticsOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get analyticsOfflineTitle;

  /// No description provided for @analyticsOfflineDescription.
  ///
  /// In en, this message translates to:
  /// **'Check the connection and try again.'**
  String get analyticsOfflineDescription;

  /// No description provided for @analyticsExported.
  ///
  /// In en, this message translates to:
  /// **'The CSV file is downloading.'**
  String get analyticsExported;

  /// No description provided for @analyticsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be exported. Try again in a moment.'**
  String get analyticsExportFailed;

  /// No description provided for @analyticsExportForbidden.
  ///
  /// In en, this message translates to:
  /// **'Exporting is not available for your role.'**
  String get analyticsExportForbidden;

  /// No description provided for @metricsTitle.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get metricsTitle;

  /// No description provided for @metricsDescription.
  ///
  /// In en, this message translates to:
  /// **'Attendance figures of the events of a period. They are aggregates: no names, phone numbers or profile links.'**
  String get metricsDescription;

  /// No description provided for @metricsLastRecalculated.
  ///
  /// In en, this message translates to:
  /// **'Recalculated {time}'**
  String metricsLastRecalculated(String time);

  /// No description provided for @metricsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose another period or other filters.'**
  String get metricsEmptyDescription;

  /// No description provided for @metricsFilterType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get metricsFilterType;

  /// No description provided for @metricsFilterRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording status'**
  String get metricsFilterRecording;

  /// No description provided for @metricsRecordingPending.
  ///
  /// In en, this message translates to:
  /// **'Not yet recorded'**
  String get metricsRecordingPending;

  /// No description provided for @metricsRecordingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get metricsRecordingRecorded;

  /// No description provided for @metricsRecordingNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get metricsRecordingNotRecorded;

  /// No description provided for @metricsExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get metricsExportCsv;

  /// No description provided for @metricsExportWeeklySemantics.
  ///
  /// In en, this message translates to:
  /// **'Export Weekly Attended Participations as CSV'**
  String get metricsExportWeeklySemantics;

  /// No description provided for @metricsExportEventsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Export the figures of each event as CSV'**
  String get metricsExportEventsSemantics;

  /// No description provided for @metricsWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Attended Participations'**
  String get metricsWeeklyTitle;

  /// No description provided for @metricsWeeklyDescription.
  ///
  /// In en, this message translates to:
  /// **'Participant records of the events of each week (Monday to Sunday, Almaty time) plus the Organizer\'s automatic record of each recorded event.'**
  String get metricsWeeklyDescription;

  /// No description provided for @metricsWeeklyTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly Attended Participations by week'**
  String get metricsWeeklyTableLabel;

  /// No description provided for @metricsWeeklyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No weeks in this period'**
  String get metricsWeeklyEmptyTitle;

  /// No description provided for @metricsColumnWeek.
  ///
  /// In en, this message translates to:
  /// **'Week starting'**
  String get metricsColumnWeek;

  /// No description provided for @metricsColumnAttended.
  ///
  /// In en, this message translates to:
  /// **'Attended participations'**
  String get metricsColumnAttended;

  /// No description provided for @metricsAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance Rate per event'**
  String get metricsAttendanceTitle;

  /// No description provided for @metricsAttendanceDescription.
  ///
  /// In en, this message translates to:
  /// **'Participant records divided by attendance confirmations. The Organizer\'s automatic record is not counted; with no confirmations the rate is n/a.'**
  String get metricsAttendanceDescription;

  /// No description provided for @metricsAttendanceTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Attendance Rate per event'**
  String get metricsAttendanceTableLabel;

  /// No description provided for @metricsFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill Rate per event'**
  String get metricsFillTitle;

  /// No description provided for @metricsFillDescription.
  ///
  /// In en, this message translates to:
  /// **'Participants at the start divided by the capacity, in which the Organizer counts.'**
  String get metricsFillDescription;

  /// No description provided for @metricsFillTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Fill Rate per event'**
  String get metricsFillTableLabel;

  /// No description provided for @metricsEventsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No events in this period'**
  String get metricsEventsEmptyTitle;

  /// No description provided for @metricsColumnEventId.
  ///
  /// In en, this message translates to:
  /// **'Event ID'**
  String get metricsColumnEventId;

  /// No description provided for @metricsColumnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get metricsColumnType;

  /// No description provided for @metricsColumnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get metricsColumnCategory;

  /// No description provided for @metricsColumnStart.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get metricsColumnStart;

  /// No description provided for @metricsColumnRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording status'**
  String get metricsColumnRecording;

  /// No description provided for @metricsColumnRecords.
  ///
  /// In en, this message translates to:
  /// **'Participant records'**
  String get metricsColumnRecords;

  /// No description provided for @metricsColumnConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Confirmations'**
  String get metricsColumnConfirmations;

  /// No description provided for @metricsColumnAttendanceRate.
  ///
  /// In en, this message translates to:
  /// **'Attendance Rate'**
  String get metricsColumnAttendanceRate;

  /// No description provided for @metricsColumnAtStart.
  ///
  /// In en, this message translates to:
  /// **'Participants at start'**
  String get metricsColumnAtStart;

  /// No description provided for @metricsColumnCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get metricsColumnCapacity;

  /// No description provided for @metricsColumnFillRate.
  ///
  /// In en, this message translates to:
  /// **'Fill Rate'**
  String get metricsColumnFillRate;

  /// No description provided for @funnelTitle.
  ///
  /// In en, this message translates to:
  /// **'Funnel'**
  String get funnelTitle;

  /// No description provided for @funnelDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily counters added up for the period: event views, joins, confirmations and attendances.'**
  String get funnelDescription;

  /// No description provided for @funnelNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Counters, not people'**
  String get funnelNoteTitle;

  /// No description provided for @funnelNote.
  ///
  /// In en, this message translates to:
  /// **'Every figure is a count of events, not of people: the same person can be counted more than once. Attended counts participant Attendance Records only; the Organizer\'s automatic record is not counted.'**
  String get funnelNote;

  /// No description provided for @funnelTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Total for the period'**
  String get funnelTotalsTitle;

  /// No description provided for @funnelStepView.
  ///
  /// In en, this message translates to:
  /// **'Event views'**
  String get funnelStepView;

  /// No description provided for @funnelStepJoin.
  ///
  /// In en, this message translates to:
  /// **'Joins'**
  String get funnelStepJoin;

  /// No description provided for @funnelStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirmations'**
  String get funnelStepConfirm;

  /// No description provided for @funnelStepAttend.
  ///
  /// In en, this message translates to:
  /// **'Attendances'**
  String get funnelStepAttend;

  /// No description provided for @funnelDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get funnelDaysTitle;

  /// No description provided for @funnelDaysDescription.
  ///
  /// In en, this message translates to:
  /// **'The four counters for each day of the period.'**
  String get funnelDaysDescription;

  /// No description provided for @funnelTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Funnel by day'**
  String get funnelTableLabel;

  /// No description provided for @funnelEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No counters in this period'**
  String get funnelEmptyTitle;

  /// No description provided for @countersTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily counters'**
  String get countersTitle;

  /// No description provided for @countersDescription.
  ///
  /// In en, this message translates to:
  /// **'The anonymous counters behind the funnel. A row holds no name, phone number, user ID or device ID.'**
  String get countersDescription;

  /// No description provided for @countersTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily counters'**
  String get countersTableLabel;

  /// No description provided for @countersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No counters in this period'**
  String get countersEmptyTitle;

  /// No description provided for @countersFilterName.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get countersFilterName;

  /// No description provided for @countersColumnName.
  ///
  /// In en, this message translates to:
  /// **'Event name'**
  String get countersColumnName;

  /// No description provided for @countersColumnPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get countersColumnPlatform;

  /// No description provided for @countersColumnAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get countersColumnAppVersion;

  /// No description provided for @countersColumnScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get countersColumnScreen;

  /// No description provided for @countersColumnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get countersColumnCategory;

  /// No description provided for @countersColumnEventType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get countersColumnEventType;

  /// No description provided for @countersColumnCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get countersColumnCount;

  /// No description provided for @counterScreenView.
  ///
  /// In en, this message translates to:
  /// **'Screen view'**
  String get counterScreenView;

  /// No description provided for @counterEventView.
  ///
  /// In en, this message translates to:
  /// **'Event view'**
  String get counterEventView;

  /// No description provided for @counterJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get counterJoin;

  /// No description provided for @counterConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get counterConfirm;

  /// No description provided for @counterAttend.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get counterAttend;

  /// No description provided for @counterCreate.
  ///
  /// In en, this message translates to:
  /// **'Event created'**
  String get counterCreate;

  /// No description provided for @counterPublish.
  ///
  /// In en, this message translates to:
  /// **'Event published'**
  String get counterPublish;

  /// No description provided for @counterReport.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get counterReport;

  /// No description provided for @counterShareOpened.
  ///
  /// In en, this message translates to:
  /// **'Share link opened'**
  String get counterShareOpened;

  /// No description provided for @userCountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Users from Kazakhstan'**
  String get userCountsTitle;

  /// No description provided for @userCountsDescription.
  ///
  /// In en, this message translates to:
  /// **'Unique signed-in users active each day whose phone number starts with +7 7 or whose app region is Kazakhstan, counted once a day at 00:15 Almaty time.'**
  String get userCountsDescription;

  /// No description provided for @userCountsWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Close to the legal-representative duty'**
  String get userCountsWarningTitle;

  /// No description provided for @userCountsWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'The average of daily users is above {threshold}. Prepare for the legal-representative duty.'**
  String userCountsWarningMessage(String threshold);

  /// No description provided for @userCountsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get userCountsSummaryTitle;

  /// No description provided for @userCountsAverageDaily.
  ///
  /// In en, this message translates to:
  /// **'Average daily users, {month}'**
  String userCountsAverageDaily(String month);

  /// No description provided for @userCountsAverageMonthly.
  ///
  /// In en, this message translates to:
  /// **'Average monthly users, last {months} months'**
  String userCountsAverageMonthly(int months);

  /// No description provided for @userCountsLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest daily count, {day}'**
  String userCountsLatest(String day);

  /// No description provided for @userCountsLatestNone.
  ///
  /// In en, this message translates to:
  /// **'Latest daily count'**
  String get userCountsLatestNone;

  /// No description provided for @userCountsGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests per day, last month'**
  String get userCountsGuests;

  /// No description provided for @userCountsGuestsValue.
  ///
  /// In en, this message translates to:
  /// **'{value} (estimate by device)'**
  String userCountsGuestsValue(String value);

  /// No description provided for @userCountsMethod.
  ///
  /// In en, this message translates to:
  /// **'Method version'**
  String get userCountsMethod;

  /// No description provided for @userCountsDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily counts'**
  String get userCountsDailyTitle;

  /// No description provided for @userCountsDailyDescription.
  ///
  /// In en, this message translates to:
  /// **'One count per day from the 00:15 job. The CSV holds dates and counts only.'**
  String get userCountsDailyDescription;

  /// No description provided for @userCountsTableLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily counts of users from Kazakhstan'**
  String get userCountsTableLabel;

  /// No description provided for @userCountsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No counts in this period'**
  String get userCountsEmptyTitle;

  /// No description provided for @userCountsColumnCount.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get userCountsColumnCount;

  /// No description provided for @userCountsExportSemantics.
  ///
  /// In en, this message translates to:
  /// **'Export the daily counts of users from Kazakhstan as CSV'**
  String get userCountsExportSemantics;
}

class _AdminAnalyticsLocalizationsDelegate
    extends LocalizationsDelegate<AdminAnalyticsLocalizations> {
  const _AdminAnalyticsLocalizationsDelegate();

  @override
  Future<AdminAnalyticsLocalizations> load(Locale locale) {
    return SynchronousFuture<AdminAnalyticsLocalizations>(
      lookupAdminAnalyticsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AdminAnalyticsLocalizationsDelegate old) => false;
}

AdminAnalyticsLocalizations lookupAdminAnalyticsLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AdminAnalyticsLocalizationsEn();
    case 'kk':
      return AdminAnalyticsLocalizationsKk();
    case 'ru':
      return AdminAnalyticsLocalizationsRu();
  }

  throw FlutterError(
    'AdminAnalyticsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
