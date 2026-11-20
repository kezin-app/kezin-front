import 'package:design_system/src/pickers/internal/kezin_calendar_dates.dart';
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
}
