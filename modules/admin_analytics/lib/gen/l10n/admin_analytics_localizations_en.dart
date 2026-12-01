// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_analytics_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AdminAnalyticsLocalizationsEn extends AdminAnalyticsLocalizations {
  AdminAnalyticsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get analyticsTabsLabel => 'Sections of the metrics';

  @override
  String get analyticsTabMetrics => 'Metrics';

  @override
  String get analyticsTabUserCounts => 'Users from Kazakhstan';

  @override
  String get analyticsRefresh => 'Refresh';

  @override
  String get analyticsRetry => 'Try again';

  @override
  String get analyticsPeriodLabel => 'Period';

  @override
  String get analyticsPeriodApply => 'Apply';

  @override
  String get analyticsPeriodCancel => 'Cancel';

  @override
  String get analyticsFilterAll => 'All';

  @override
  String get analyticsFilterCategory => 'Category';

  @override
  String get analyticsEventTypePublic => 'Public';

  @override
  String get analyticsEventTypePrivate => 'Private';

  @override
  String get analyticsPlatformIos => 'iOS';

  @override
  String get analyticsPlatformAndroid => 'Android';

  @override
  String get analyticsPlatformWeb => 'Web';

  @override
  String get analyticsNone => '—';

  @override
  String get analyticsNotAvailable => 'n/a';

  @override
  String analyticsPercent(int value) {
    return '$value %';
  }

  @override
  String analyticsPagination(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get analyticsColumnDay => 'Day';

  @override
  String get analyticsEmptyDescription =>
      'Choose another period or other filters.';

  @override
  String get analyticsErrorTitle => 'The figures did not load';

  @override
  String get analyticsErrorDescription => 'Try again in a moment.';

  @override
  String get analyticsErrorRange =>
      'The period is not valid. Choose a start date that is not after the end date, with at most 400 days between them.';

  @override
  String get analyticsOfflineTitle => 'No connection';

  @override
  String get analyticsOfflineDescription =>
      'Check the connection and try again.';

  @override
  String get analyticsExported => 'The CSV file is downloading.';

  @override
  String get analyticsExportFailed =>
      'The file could not be exported. Try again in a moment.';

  @override
  String get analyticsExportForbidden =>
      'Exporting is not available for your role.';

  @override
  String get metricsTitle => 'Metrics';

  @override
  String get metricsDescription =>
      'Attendance figures of the events of a period. They are aggregates: no names, phone numbers or profile links.';

  @override
  String metricsLastRecalculated(String time) {
    return 'Recalculated $time';
  }

  @override
  String get metricsEmptyDescription =>
      'Choose another period or other filters.';

  @override
  String get metricsFilterType => 'Event type';

  @override
  String get metricsFilterRecording => 'Recording status';

  @override
  String get metricsRecordingPending => 'Not yet recorded';

  @override
  String get metricsRecordingRecorded => 'Recorded';

  @override
  String get metricsRecordingNotRecorded => 'Not recorded';

  @override
  String get metricsExportCsv => 'Export CSV';

  @override
  String get metricsExportWeeklySemantics =>
      'Export Weekly Attended Participations as CSV';

  @override
  String get metricsExportEventsSemantics =>
      'Export the figures of each event as CSV';

  @override
  String get metricsWeeklyTitle => 'Weekly Attended Participations';

  @override
  String get metricsWeeklyDescription =>
      'Participant records of the events of each week (Monday to Sunday, Almaty time) plus the Organizer\'s automatic record of each recorded event.';

  @override
  String get metricsWeeklyTableLabel =>
      'Weekly Attended Participations by week';

  @override
  String get metricsWeeklyEmptyTitle => 'No weeks in this period';

  @override
  String get metricsColumnWeek => 'Week starting';

  @override
  String get metricsColumnAttended => 'Attended participations';

  @override
  String get metricsAttendanceTitle => 'Attendance Rate per event';

  @override
  String get metricsAttendanceDescription =>
      'Participant records divided by attendance confirmations. The Organizer\'s automatic record is not counted; with no confirmations the rate is n/a.';

  @override
  String get metricsAttendanceTableLabel => 'Attendance Rate per event';

  @override
  String get metricsFillTitle => 'Fill Rate per event';

  @override
  String get metricsFillDescription =>
      'Participants at the start divided by the capacity, in which the Organizer counts.';

  @override
  String get metricsFillTableLabel => 'Fill Rate per event';

  @override
  String get metricsEventsEmptyTitle => 'No events in this period';

  @override
  String get metricsColumnEventId => 'Event ID';

  @override
  String get metricsColumnType => 'Type';

  @override
  String get metricsColumnCategory => 'Category';

  @override
  String get metricsColumnStart => 'Start date';

  @override
  String get metricsColumnRecording => 'Recording status';

  @override
  String get metricsColumnRecords => 'Participant records';

  @override
  String get metricsColumnConfirmations => 'Confirmations';

  @override
  String get metricsColumnAttendanceRate => 'Attendance Rate';

  @override
  String get metricsColumnAtStart => 'Participants at start';

  @override
  String get metricsColumnCapacity => 'Capacity';

  @override
  String get metricsColumnFillRate => 'Fill Rate';

  @override
  String get userCountsTitle => 'Users from Kazakhstan';

  @override
  String get userCountsDescription =>
      'Unique signed-in users active each day whose phone number starts with +7 7 or whose app region is Kazakhstan, counted once a day at 00:15 Almaty time.';

  @override
  String get userCountsWarningTitle => 'Close to the legal-representative duty';

  @override
  String userCountsWarningMessage(String threshold) {
    return 'The average of daily users is above $threshold. Prepare for the legal-representative duty.';
  }

  @override
  String get userCountsSummaryTitle => 'Summary';

  @override
  String userCountsAverageDaily(String month) {
    return 'Average daily users, $month';
  }

  @override
  String userCountsAverageMonthly(int months) {
    return 'Average monthly users, last $months months';
  }

  @override
  String userCountsLatest(String day) {
    return 'Latest daily count, $day';
  }

  @override
  String get userCountsLatestNone => 'Latest daily count';

  @override
  String get userCountsGuests => 'Guests per day, last month';

  @override
  String userCountsGuestsValue(String value) {
    return '$value (estimate by device)';
  }

  @override
  String get userCountsMethod => 'Method version';

  @override
  String get userCountsDailyTitle => 'Daily counts';

  @override
  String get userCountsDailyDescription =>
      'One count per day from the 00:15 job. The CSV holds dates and counts only.';

  @override
  String get userCountsTableLabel => 'Daily counts of users from Kazakhstan';

  @override
  String get userCountsEmptyTitle => 'No counts in this period';

  @override
  String get userCountsColumnCount => 'Users';

  @override
  String get userCountsExportSemantics =>
      'Export the daily counts of users from Kazakhstan as CSV';
}
