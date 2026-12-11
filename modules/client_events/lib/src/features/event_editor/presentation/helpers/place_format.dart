import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

/// "10:00–22:00" of the intervals; "24:00" is shown as "00:00" (as on the
/// event page).
String placeIntervalsText(List<PlaceInterval> intervals) => intervals
    .map(
      (interval) => '${_clock(interval.opens)}–${_clock(interval.closes)}',
    )
    .join(', ');

String _clock(String value) => value == '24:00' ? '00:00' : value;

/// The hours line of a place card: the hours of the event date, the access
/// rule of a nature place, or "Hours not specified" (BRQ-04 S7.2, R14).
String placeHoursText(BuildContext context, PlaceSummary place) {
  final l10n = context.l10n;
  final hours = place.hours;
  if (hours != null) {
    if (hours.isClosed || hours.intervals.isEmpty) {
      return l10n.eventPlaceClosedOnDate;
    }
    return l10n.eventPlaceHoursOpen(placeIntervalsText(hours.intervals));
  }
  final access = place.access;
  if (access != null) {
    final parts = [
      access.seasonText,
      access.entryText,
      if (access.passRequired ?? false) l10n.eventPlacePassRequired,
    ].whereType<String>().where((part) => part.isNotEmpty);
    if (parts.isNotEmpty) return parts.join(' · ');
  }
  return l10n.eventPlaceHoursUnknown;
}

/// "Sat, Nov 14": the Almaty date of the event the opening hours are for
/// (BRQ-04 S7.2); null without an event time, or for a place without hours
/// by date (an access rule).
String? placeHoursDateText(
  BuildContext context,
  PlaceSummary place,
  DateTime? eventAt,
) {
  if (eventAt == null || place.hours == null) return null;
  final locale = Localizations.localeOf(context).toLanguageTag();
  return toBeginningOfSentenceCase(
    DateFormat.MMMEd(locale).format(almatyWallTime(eventAt)),
  );
}

/// "As of 12 Nov 2026" for the date the hours were last checked; null
/// without a date or with one that cannot be read.
String? placeCheckedText(BuildContext context, PlaceSummary place) {
  final checked = DateTime.tryParse(place.checkedAt ?? '');
  if (checked == null) return null;
  final locale = Localizations.localeOf(context).toLanguageTag();
  return context.l10n.eventPlaceAsOf(DateFormat.yMMMd(locale).format(checked));
}

/// A place photo for a [logicalWidth] wide slot.
ImageProvider? placeImage(
  BuildContext context,
  String? url, {
  required double logicalWidth,
}) => url == null
    ? null
    : resolveMediaImage(
        url,
        baseUrl: Env.api.url,
        version: url,
        maxWidth: mediaDecodeSize(context, logicalWidth),
      );

/// Days in a row, `first` to `last` (1 = Monday), with the same hours; no
/// `intervals` means closed.
typedef PlaceWeekdays = ({
  int first,
  int last,
  List<PlaceInterval> intervals,
});

/// The week as runs of days with the same hours, Monday first; a day
/// missing from [weeklyHours] is closed.
List<PlaceWeekdays> placeWeekGroups(
  Map<int, List<PlaceInterval>> weeklyHours,
) {
  final groups = <PlaceWeekdays>[];
  for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
    final intervals = weeklyHours[day] ?? const <PlaceInterval>[];
    final previous = groups.lastOrNull;
    if (previous != null && listEquals(previous.intervals, intervals)) {
      groups.last = (first: previous.first, last: day, intervals: intervals);
    } else {
      groups.add((first: day, last: day, intervals: intervals));
    }
  }
  return groups;
}

/// "Mon – Thu", or the full name of a single day.
String placeWeekdaysText(BuildContext context, PlaceWeekdays days) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  String name(DateFormat format, int day) =>
      // 1 November 2026 is a Sunday.
      toBeginningOfSentenceCase(format.format(DateTime(2026, 11, 1 + day)));
  if (days.first == days.last) return name(DateFormat.EEEE(locale), days.first);
  final short = DateFormat.E(locale);
  return '${name(short, days.first)} – ${name(short, days.last)}';
}
