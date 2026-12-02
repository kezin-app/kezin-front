// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientAttendanceLocalizationsEn extends ClientAttendanceLocalizations {
  ClientAttendanceLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get eventQrTitle => 'Event QR code';

  @override
  String get eventQrHint =>
      'Show this code to participants at the meeting point.';

  @override
  String eventQrMarked(int marked, int total) {
    return 'Marked $marked of $total';
  }

  @override
  String eventQrWindow(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat(
      'd MMM, HH:mm',
      localeName,
    );
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat(
      'd MMM, HH:mm',
      localeName,
    );
    final String toString = toDateFormat.format(to);

    return 'The code works from $fromString to $toString.';
  }

  @override
  String get eventQrNotYetValid => 'The code is not active yet.';

  @override
  String get eventQrExpired => 'The code is no longer active.';

  @override
  String get eventQrLoadingTitle => 'Loading the code';

  @override
  String get eventQrLoadingDescription => 'Just a moment.';

  @override
  String get eventQrUnavailableTitle => 'The code is not available';

  @override
  String get eventQrUnavailableDescription =>
      'A QR code is shown only to the Organizer of a published event that has not been cancelled.';

  @override
  String get eventQrOfflineTitle => 'No connection';

  @override
  String get eventQrOfflineDescription =>
      'Connect to the internet to show the code.';

  @override
  String get eventQrErrorTitle => 'Could not load the code';

  @override
  String get eventQrRetry => 'Try again';

  @override
  String get eventQrBack => 'Back';
}
