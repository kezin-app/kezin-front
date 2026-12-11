// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_plans_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientPlansLocalizationsEn extends ClientPlansLocalizations {
  ClientPlansLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get planDraftUntitled => 'Untitled event';

  @override
  String get planNoDate => 'Date not set';

  @override
  String planDateTime(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString · $timeString';
  }

  @override
  String planDay(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.d(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String planMonth(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String planWeekday(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.E(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get planStatusGoing => 'You are going';

  @override
  String get planStatusPending => 'Request sent';

  @override
  String get planStatusWaitlisted => 'On the waitlist';

  @override
  String planStatusWaitlistedPosition(int position) {
    return 'Waitlist: place $position';
  }

  @override
  String get planStatusOrganizing => 'You organize';

  @override
  String get planStatusDraft => 'Draft';

  @override
  String get planStatusUnderReview => 'Under review';

  @override
  String get planStatusCancelled => 'Cancelled';

  @override
  String planStatusCancelledWithReason(String reason) {
    return 'Cancelled: $reason';
  }

  @override
  String get planActionConfirm => 'I\'m coming';

  @override
  String get planActionShowQr => 'Show QR';

  @override
  String get planActionScanQr => 'Scan QR';

  @override
  String get planUpcomingEmptyTitle => 'No upcoming events';

  @override
  String get planUpcomingEmptyDescription =>
      'Events you join or organize will appear here.';

  @override
  String get planFindEvent => 'Find an event';

  @override
  String get planCreateEvent => 'Create an event';

  @override
  String get planLoadErrorTitle => 'Could not load your events';

  @override
  String get planLoadErrorDescription => 'Try again in a moment.';

  @override
  String get planOfflineDescription => 'Check your connection and try again.';

  @override
  String get planOfflineBanner =>
      'No connection. This is the list from your last visit.';

  @override
  String get planRetry => 'Retry';

  @override
  String get planTabUpcoming => 'Upcoming';

  @override
  String get planTabPast => 'Past';

  @override
  String get planTabsLabel => 'My events lists';

  @override
  String get planStatusAttended => 'You were there';

  @override
  String get planStatusMissed => 'Missed';

  @override
  String get planStatusUnrecorded => 'Attendance not recorded yet';

  @override
  String get planStatusAuthor => 'You organized this event';

  @override
  String get planStatusAuthorRecorded =>
      'You organized this event · Attendance recorded';

  @override
  String get planStatusAuthorNotRecorded =>
      'You organized this event · Attendance not recorded';

  @override
  String get planActionCheckOff => 'Check off who came';

  @override
  String get planPastEmptyTitle => 'No past events yet';

  @override
  String get planPastEmptyDescription =>
      'Events you attended or organized will stay here.';

  @override
  String get planTabSaved => 'Saved';

  @override
  String get planSavedEnded => 'Ended';

  @override
  String get planSavedHidden => 'Unavailable';

  @override
  String get planSavedFull => 'No seats';

  @override
  String planSavedSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '1 seat left',
    );
    return '$_temp0';
  }

  @override
  String get planSavedRemoved => 'Removed from saved';

  @override
  String get planSavedUndo => 'Undo';

  @override
  String get planSavedUpdateFailed =>
      'Could not update saved events. Try again.';

  @override
  String get planSavedEmptyTitle => 'Nothing saved yet';

  @override
  String get planSavedEmptyDescription =>
      'Tap the bookmark on an event card to save it for later.';

  @override
  String get planChatEntry => 'Chat';

  @override
  String planChatEntryUnread(String count) {
    return 'Chat · $count';
  }

  @override
  String get myEventsWallTitle => 'Your meetups will be here';

  @override
  String get myEventsWallDescription =>
      'Register and the meetups you join will appear here together with their chats.';

  @override
  String get myEventsWallBenefitSignUps => 'Your sign-ups and your meetups';

  @override
  String get myEventsWallBenefitChats => 'Meetup chats';

  @override
  String get myEventsWallBenefitReminders =>
      'Reminders and attendance confirmation';
}
