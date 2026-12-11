import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:flutter/widgets.dart';

const _weekdays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

/// The title and message of the warning about a place that is closed at the
/// event time (BRQ-04 A19, AC17); with [hoursChanged] it is the notice that
/// the hours changed after publication (A20). The hours are informational:
/// the message never promises anything (R14).
({String title, String message}) placeClosedWarning(
  BuildContext context, {
  required PlaceSummary place,
  required DateTime startAt,
  bool hoursChanged = false,
}) {
  final l10n = context.l10n;
  final start = almatyWallTime(startAt);
  final weekday = _weekdays[start.weekday - 1];
  final intervals = place.hours?.intervals ?? const <PlaceInterval>[];
  final closedAllDay = (place.hours?.isClosed ?? true) || intervals.isEmpty;
  final hours = placeIntervalsText(intervals);
  final time = editorClockText(start);
  if (hoursChanged) {
    return (
      title: l10n.eventEditorHoursChangedTitle,
      message: closedAllDay
          ? l10n.eventEditorHoursChangedDayMessage(place.name, weekday)
          : l10n.eventEditorHoursChangedMessage(
              place.name,
              weekday,
              hours,
              time,
            ),
    );
  }
  return (
    title: l10n.eventPlaceClosedAtTime,
    message: closedAllDay
        ? l10n.eventEditorPlaceClosedDayMessage(place.name, weekday)
        : l10n.eventEditorPlaceClosedMessage(place.name, weekday, hours, time),
  );
}
