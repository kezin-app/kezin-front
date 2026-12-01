import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_place_hours.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_skill_level.dart';
import 'package:flutter/widgets.dart';

/// Kazakhstan's Almaty time is UTC+5 all year (no daylight saving).
const _almatyOffset = Duration(hours: 5);

/// [time] on the Almaty wall clock, as a plain (non-UTC) date time, so the
/// localized formats print it as people there read it.
DateTime almatyTime(DateTime time) => time.toUtc().add(_almatyOffset);

/// `HH:mm` of an opening hour; the contract's `24:00` reads as `00:00`.
String hoursOfDay(String value) => value.startsWith('24:') ? '00:00' : value;

/// "Sat, Nov 7" and "08:00 – 11:00" of the event, in Almaty time; null
/// parts are left out.
List<String> eventWhenLines(BuildContext context, EventPageDetail event) {
  final l10n = context.l10n;
  final start = event.startAt;
  if (start == null) return const [];
  final end = event.endAt;
  final startLocal = almatyTime(start);
  return [
    l10n.eventPageDate(startLocal),
    if (end == null)
      l10n.eventPageTimeStart(startLocal)
    else
      l10n.eventPageTimeRange(startLocal, almatyTime(end)),
  ];
}

/// "10:00–18:00, 19:00–22:00".
String hoursIntervalsText(List<EventHoursInterval> intervals) => [
  for (final interval in intervals)
    '${hoursOfDay(interval.opens)}–${hoursOfDay(interval.closes)}',
].join(', ');

String languageName(BuildContext context, String code) {
  final l10n = context.l10n;
  return switch (code) {
    'ru' => l10n.eventPageLanguageRu,
    'kk' => l10n.eventPageLanguageKk,
    'en' => l10n.eventPageLanguageEn,
    _ => l10n.eventPageLanguageOther,
  };
}

String skillLevelName(BuildContext context, EventSkillLevel level) {
  final l10n = context.l10n;
  return switch (level) {
    EventSkillLevel.any => l10n.eventPageSkillAny,
    EventSkillLevel.beginner => l10n.eventPageSkillBeginner,
    EventSkillLevel.intermediate => l10n.eventPageSkillIntermediate,
    EventSkillLevel.advanced => l10n.eventPageSkillAdvanced,
  };
}
