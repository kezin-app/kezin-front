import 'package:design_system/src/common/pickers/internal/kezin_calendar_dates.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Locale texts of the pickers, formatted with `intl` for the locale of
/// the given context (ru, kk, en; an unknown locale falls back to
/// English). Month and weekday names start with a capital letter as in
/// Figma.
class KezinCalendarText {
  KezinCalendarText.of(BuildContext context)
    : _locale =
          Intl.verifiedLocale(
            Localizations.localeOf(context).toString(),
            DateFormat.localeExists,
            onFailure: (_) => _fallback,
          ) ??
          _fallback;

  static const String _fallback = 'en_US';

  /// A Sunday, the start of the reference week for weekday names.
  static final DateTime _referenceSunday = DateTime(2023);

  final String _locale;

  static String _capitalized(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// "Октябрь 2026": the stand-alone month name and the year.
  String month(DateTime month) =>
      _capitalized(DateFormat('LLLL y', _locale).format(month));

  /// Short weekday names in grid order, starting on [firstDayOfWeekIndex].
  List<String> weekdays(int firstDayOfWeekIndex) => [
    for (var i = 0; i < KezinCalendarDates.daysInWeek; i++)
      _capitalized(
        DateFormat.E(_locale).format(
          KezinCalendarDates.addDays(
            _referenceSunday,
            (firstDayOfWeekIndex + i) % KezinCalendarDates.daysInWeek,
          ),
        ),
      ),
  ];

  /// The locale's long date: "31 октября 2026 г.", "October 31, 2026".
  String date(DateTime date) => DateFormat.yMMMMd(_locale).format(date);

  /// The long date without the year: the start of a range in one year.
  String dateWithoutYear(DateTime date) =>
      DateFormat.MMMMd(_locale).format(date);

  /// What a screen reader says for a day cell: "Saturday, October 31, 2026".
  String dayLabel(DateTime date) => DateFormat.yMMMMEEEEd(_locale).format(date);

  /// The locale's numeric date of the fields: "07.11.2026", "11/7/2026".
  String numericDate(DateTime date) => DateFormat.yMd(_locale).format(date);

  /// A period in the numeric format; the start drops the year when both
  /// ends share it: "12.11 – 18.11.2026".
  String numericRange(DateTimeRange range) {
    final start = range.start.year == range.end.year
        ? DateFormat.Md(_locale).format(range.start)
        : numericDate(range.start);
    return '$start$rangeSeparator${numericDate(range.end)}';
  }

  /// Between the two dates of a period.
  static const String rangeSeparator = ' – ';

  /// The date of [text] in the locale's numeric format, or null. Day and
  /// month may have one digit; the date must exist (no 31.02).
  DateTime? parseNumericDate(String text) =>
      _parse(DateFormat.yMd(_locale), text.trim());

  /// The period of [text]: two numeric dates separated by a dash; the
  /// start may leave out its year, which is then the end's (the year
  /// before when the start would fall after the end). Null when
  /// either date cannot be read; the order is not checked (the start can
  /// be after the end).
  ({DateTime start, DateTime end})? parseNumericRange(String text) {
    final parts = text.trim().split(RegExp(r'\s*[-–—]\s*'));
    if (parts.length != 2) return null;
    final end = parseNumericDate(parts[1]);
    if (end == null) return null;
    var start = parseNumericDate(parts[0]);
    if (start == null) {
      final dayMonth = _parse(DateFormat.Md(_locale), parts[0]);
      if (dayMonth == null) return null;
      start = DateTime(end.year, dayMonth.month, dayMonth.day);
      // "28.12 – 03.01.2027": a yearless start after the end is in the
      // year before.
      if (start.isAfter(end)) {
        start = DateTime(end.year - 1, dayMonth.month, dayMonth.day);
      }
    }
    return (start: start, end: end);
  }

  static DateTime? _parse(DateFormat format, String text) {
    if (text.isEmpty) return null;
    try {
      final date = format.parseStrict(text);
      return DateTime(date.year, date.month, date.day);
    } on FormatException {
      return null;
    }
  }

  /// 24-hour time of the fields: "08:05".
  static String time(TimeOfDay time) =>
      '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';

  /// The time of [text] ("8:05", "08:05", "0805", "8.05"), or null.
  static TimeOfDay? parseTime(String text) {
    final match = RegExp(r'^(\d{1,2})[:.]?(\d{2})$').firstMatch(text.trim());
    if (match == null) return null;
    final hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '');
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// "14.12": the day and the month of a masked date, the same in every
  /// locale (the year is not typed).
  static String dayMonth(int day, int month) =>
      '${_twoDigits(day)}$dayMonthSeparator${_twoDigits(month)}';

  static const String dayMonthSeparator = '.';

  static final RegExp _dayMonth = RegExp(r'^(\d{2})\.(\d{2})$');

  /// Reads a masked "ДД.ММ" text; null when it is not a day of a month
  /// (29.02 reads, 30.02 and 31.04 do not).
  static ({int day, int month})? parseDayMonth(String text) {
    final match = _dayMonth.firstMatch(text.trim());
    if (match == null) return null;
    final day = int.tryParse(match.group(1) ?? '');
    final month = int.tryParse(match.group(2) ?? '');
    if (day == null || month == null) return null;
    if (month < 1 || month > 12 || day < 1) return null;
    // 2024 is a leap year: 29.02 is a day of some year.
    if (day > DateUtils.getDaysInMonth(2024, month)) return null;
    return (day: day, month: month);
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
