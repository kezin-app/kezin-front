import 'package:client_events/src/common/event_view/domain/entities/event_place_hours.dart';

/// `HH:mm` of an opening hour; the contract's `24:00` reads as `00:00`.
String hoursOfDay(String value) => value.startsWith('24:') ? '00:00' : value;

/// "10:00–18:00, 19:00–22:00".
String hoursIntervalsText(List<EventHoursInterval> intervals) => [
  for (final interval in intervals)
    '${hoursOfDay(interval.opens)}–${hoursOfDay(interval.closes)}',
].join(', ');
