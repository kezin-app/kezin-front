// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientAttendanceLocalizationsKk extends ClientAttendanceLocalizations {
  ClientAttendanceLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get eventQrTitle => 'Кездесудің QR-коды';

  @override
  String get eventQrHint =>
      'Бұл кодты кездесу орнында қатысушыларға көрсетіңіз.';

  @override
  String eventQrMarked(int marked, int total) {
    return 'Белгіленді: $marked / $total';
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

    return 'Код $fromString бастап $toString дейін жарамды.';
  }

  @override
  String get eventQrNotYetValid => 'Код әлі жарамды емес.';

  @override
  String get eventQrExpired => 'Кодтың мерзімі аяқталды.';

  @override
  String get eventQrLoadingTitle => 'Код жүктелуде';

  @override
  String get eventQrLoadingDescription => 'Бір сәт күтіңіз.';

  @override
  String get eventQrUnavailableTitle => 'Код қолжетімсіз';

  @override
  String get eventQrUnavailableDescription =>
      'QR-код тек жарияланған және бас тартылмаған кездесудің авторына көрсетіледі.';

  @override
  String get eventQrOfflineTitle => 'Байланыс жоқ';

  @override
  String get eventQrOfflineDescription =>
      'Кодты көрсету үшін интернетке қосылыңыз.';

  @override
  String get eventQrErrorTitle => 'Кодты жүктеу мүмкін болмады';

  @override
  String get eventQrRetry => 'Қайталау';

  @override
  String get eventQrBack => 'Артқа';
}
