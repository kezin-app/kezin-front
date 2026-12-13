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
  String get analyticsTabFunnel => 'Funnel';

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
  String get analyticsFilterPlatform => 'Platform';

  @override
  String get analyticsFilterEventType => 'Event type';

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
  String get metricsColumnEvent => 'Event ID, type, category';

  @override
  String metricsEventDetails(String type, String category) {
    return '$type · $category';
  }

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
  String get funnelTitle => 'Funnel';

  @override
  String get funnelDescription =>
      'Daily counters added up for the period: event views, joins, confirmations and attendances.';

  @override
  String get funnelNoteTitle => 'Counters, not people';

  @override
  String get funnelNote =>
      'Every figure is a count of events, not of people: the same person can be counted more than once. Attended counts participant Attendance Records only; the Organizer\'s automatic record is not counted.';

  @override
  String get funnelTotalsTitle => 'Total for the period';

  @override
  String get funnelStepView => 'Event views';

  @override
  String get funnelStepJoin => 'Joins';

  @override
  String get funnelStepConfirm => 'Confirmations';

  @override
  String get funnelStepAttend => 'Attendances';

  @override
  String get funnelDaysTitle => 'By day';

  @override
  String get funnelDaysDescription =>
      'The four counters for each day of the period.';

  @override
  String get funnelTableLabel => 'Funnel by day';

  @override
  String get funnelEmptyTitle => 'No counters in this period';

  @override
  String get countersTitle => 'Daily counters';

  @override
  String get countersDescription =>
      'The anonymous counters behind the funnel. A row holds no name, phone number, user ID or device ID.';

  @override
  String get countersTableLabel => 'Daily counters';

  @override
  String get countersEmptyTitle => 'No counters in this period';

  @override
  String get countersFilterName => 'Counter';

  @override
  String get countersColumnName => 'Event name';

  @override
  String get countersColumnPlatform => 'Platform';

  @override
  String get countersColumnAppVersion => 'App version';

  @override
  String get countersColumnScreen => 'Screen';

  @override
  String get countersColumnCategory => 'Category';

  @override
  String get countersColumnEventType => 'Event type';

  @override
  String get countersColumnCount => 'Count';

  @override
  String get counterScreenView => 'Screen view';

  @override
  String get counterEventView => 'Event view';

  @override
  String get counterJoin => 'Join';

  @override
  String get counterConfirm => 'Confirmation';

  @override
  String get counterAttend => 'Attendance';

  @override
  String get counterCreate => 'Event created';

  @override
  String get counterPublish => 'Event published';

  @override
  String get counterReport => 'Report sent';

  @override
  String get counterShareOpened => 'Share link opened';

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
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Average monthly users, last $months months',
      one: 'Average monthly users, last month',
      zero: 'Average monthly users',
    );
    return '$_temp0';
  }

  @override
  String userCountsLatest(String day) {
    return 'Latest daily count, $day';
  }

  @override
  String get userCountsLatestNone => 'Latest daily count';

  @override
  String get userCountsGuests =>
      'Guests per day, last month (estimate by device)';

  @override
  String userCountsMethod(String version) {
    return 'Method version: $version';
  }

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
