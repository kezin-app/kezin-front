// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_events_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientEventsLocalizationsEn extends ClientEventsLocalizations {
  ClientEventsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get eventPageTitle => 'Event';

  @override
  String get eventPageLoadingTitle => 'Loading the event';

  @override
  String get eventPageLoadingDescription => 'Just a moment.';

  @override
  String get eventPageNotFoundTitle => 'Event not found';

  @override
  String get eventPageNotFoundDescription =>
      'It may have been removed or is no longer available.';

  @override
  String get eventPageBack => 'Back';

  @override
  String get eventPageRetry => 'Try again';

  @override
  String get eventPageErrorTitle => 'Couldn\'t load the event';

  @override
  String get eventPageOfflineTitle => 'No connection';

  @override
  String get eventPageOfflineDescription =>
      'Connect to the internet and try again.';

  @override
  String get eventPageRateLimitedTitle => 'Too many requests';

  @override
  String get eventPageRateLimitedDescription => 'Try again in a minute.';

  @override
  String get eventPageEnded => 'Event ended';

  @override
  String get eventPageCancelled => 'Event cancelled';

  @override
  String eventPageCancelledReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get eventPageAboutTitle => 'About the event';

  @override
  String get eventPageDetailsTitle => 'Details';

  @override
  String eventPageDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String eventPageTimeRange(DateTime start, DateTime end) {
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.Hm(localeName);
    final String endString = endDateFormat.format(end);

    return '$startString – $endString';
  }

  @override
  String eventPageTimeStart(DateTime start) {
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);

    return '$startString';
  }

  @override
  String eventPageParticipants(int participants, int capacity) {
    return '$participants of $capacity going';
  }

  @override
  String eventPageSeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '$count seat left',
    );
    return '$_temp0';
  }

  @override
  String get eventPageFull => 'Full';

  @override
  String get eventPageFullWaitlist => 'Full · Waitlist';

  @override
  String eventPageLanguages(String languages) {
    return 'Languages: $languages';
  }

  @override
  String get eventPageLanguageRu => 'Russian';

  @override
  String get eventPageLanguageKk => 'Kazakh';

  @override
  String get eventPageLanguageEn => 'English';

  @override
  String get eventPageLanguageOther => 'other';

  @override
  String eventPageSkillLevel(String level) {
    return 'Level: $level';
  }

  @override
  String get eventPageSkillAny => 'any';

  @override
  String get eventPageSkillBeginner => 'beginner';

  @override
  String get eventPageSkillIntermediate => 'intermediate';

  @override
  String get eventPageSkillAdvanced => 'advanced';

  @override
  String eventPageEquipment(String equipment) {
    return 'Bring: $equipment';
  }

  @override
  String eventPageCostOutside(int amount, String covers) {
    return 'Paid outside Kezin: $amount ₸ — $covers';
  }

  @override
  String eventPageCostHowPaid(String howPaid) {
    return 'How to pay: $howPaid';
  }

  @override
  String get eventPageOrganizerTitle => 'Organizer';

  @override
  String eventPageOrganizerCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events posted',
      one: '$count event posted',
    );
    return '$_temp0';
  }

  @override
  String eventPageOrganizerAttended(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attended',
      one: '$count attended',
    );
    return '$_temp0';
  }

  @override
  String eventPageOrganizerAttendance(String rate) {
    return 'Attendance $rate';
  }

  @override
  String eventPageOrganizerAttendanceValue(int percent) {
    return '$percent %';
  }

  @override
  String get eventPageOrganizerAttendanceNone => '—';

  @override
  String get eventPageCommercial => 'Commercial';

  @override
  String get eventPageWhereTitle => 'Where';

  @override
  String eventPageMeetLabel(String address) {
    return 'Meeting point: $address';
  }

  @override
  String eventPageMeetLabelNote(String address, String note) {
    return 'Meeting point: $address ($note)';
  }

  @override
  String eventPageVisitLabel(String address) {
    return 'Event: $address';
  }

  @override
  String get eventPageRoute => 'Route';

  @override
  String get eventPageMeetMarker => 'Meeting point';

  @override
  String get eventPageVisitMarker => 'Event location';

  @override
  String eventPagePlaceHoursOpen(String intervals) {
    return 'Open $intervals';
  }

  @override
  String get eventPagePlaceHoursClosed => 'Closed on this date';

  @override
  String eventPagePlaceHoursAsOf(String hours, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$hours · as of $dateString';
  }

  @override
  String get eventPagePlaceHoursUnknown => 'Hours not specified';
}
