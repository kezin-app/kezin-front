import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_page_format.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_fact_row.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Date and time, place and district, participants and seats left,
/// languages, skill level, equipment and cost outside (BRQ-01 AC2). A
/// finished or cancelled event shows no seats line.
class EventPageFacts extends StatelessWidget {
  const EventPageFacts({required this.event, super.key});

  final EventPageDetail event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final when = eventWhenLines(context, event).join(' · ');
    final place = [
      event.place?.name,
      event.districtName,
      event.cityName,
    ].whereType<String>().where((part) => part.isNotEmpty).join(', ');
    final skill = event.skillLevel;
    final equipment = event.equipment;
    final cost = event.costOutside;
    final howPaid = cost?.howPaid;
    final languages = [
      for (final code in event.languages) languageName(context, code),
    ];
    final open =
        event.state == EventLifecycle.published ||
        event.state == EventLifecycle.other;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        if (when.isNotEmpty)
          EventPageFactRow(icon: KezinIcons.clock, text: when),
        if (place.isNotEmpty)
          EventPageFactRow(icon: KezinIcons.mapPin, text: place),
        if (open) _SeatsRow(event: event),
        if (languages.isNotEmpty)
          EventPageFactRow(
            icon: KezinIcons.info,
            text: l10n.eventPageLanguages(languages.join(', ')),
          ),
        if (skill != null)
          EventPageFactRow(
            icon: KezinIcons.info,
            text: l10n.eventPageSkillLevel(skillLevelName(context, skill)),
          ),
        if (equipment != null && equipment.isNotEmpty)
          EventPageFactRow(
            icon: KezinIcons.info,
            text: l10n.eventPageEquipment(equipment),
          ),
        if (cost != null)
          EventPageFactRow(
            icon: KezinIcons.info,
            text: [
              l10n.eventPageCostOutside(cost.amountKzt, cost.covers),
              if (howPaid != null && howPaid.isNotEmpty)
                l10n.eventPageCostHowPaid(howPaid),
            ].join('. '),
          ),
      ],
    );
  }
}

/// "5 of 12 going" with "3 seats left", or "Full" / "Full · Waitlist".
class _SeatsRow extends StatelessWidget {
  const _SeatsRow({required this.event});

  final EventPageDetail event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final participants = event.participants;
    final capacity = event.capacity;
    final seatsLeft = event.seatsLeft;
    if (participants == null || capacity == null || seatsLeft == null) {
      return const SizedBox.shrink();
    }
    final full = event.isFull || seatsLeft == 0;
    return EventPageFactRow(
      icon: KezinIcons.person,
      text: [
        l10n.eventPageParticipants(participants, capacity),
        if (!full) l10n.eventPageSeatsLeft(seatsLeft),
        if (full && event.waitlistOpen) l10n.eventPageFullWaitlist,
        if (full && !event.waitlistOpen) l10n.eventPageFull,
      ].join(' · '),
    );
  }
}
