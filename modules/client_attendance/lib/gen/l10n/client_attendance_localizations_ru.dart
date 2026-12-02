// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientAttendanceLocalizationsRu extends ClientAttendanceLocalizations {
  ClientAttendanceLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get eventQrTitle => 'QR-код встречи';

  @override
  String get eventQrHint => 'Покажите этот код участникам на месте встречи.';

  @override
  String eventQrMarked(int marked, int total) {
    return 'Отмечено $marked из $total';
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

    return 'Код действует с $fromString до $toString.';
  }

  @override
  String get eventQrNotYetValid => 'Код пока не действует.';

  @override
  String get eventQrExpired => 'Код больше не действует.';

  @override
  String get eventQrLoadingTitle => 'Загружаем код';

  @override
  String get eventQrLoadingDescription => 'Это займёт мгновение.';

  @override
  String get eventQrUnavailableTitle => 'Код недоступен';

  @override
  String get eventQrUnavailableDescription =>
      'QR-код показывается только автору опубликованной встречи, которая не отменена.';

  @override
  String get eventQrOfflineTitle => 'Нет соединения';

  @override
  String get eventQrOfflineDescription =>
      'Подключитесь к интернету, чтобы показать код.';

  @override
  String get eventQrErrorTitle => 'Не удалось загрузить код';

  @override
  String get eventQrRetry => 'Повторить';

  @override
  String get eventQrBack => 'Назад';
}
