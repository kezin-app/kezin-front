import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// When a place can be visited (BRQ-04 S7.3): the access rules of a nature
/// place (season, entry, pass) or the weekly hours of a venue, with the date
/// they are from (R14). With neither it says that the hours are not
/// specified.
class PlaceFacts extends StatelessWidget {
  const PlaceFacts({required this.place, super.key});

  final PlaceDetails place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asOf = placeCheckedText(context, place.summary);
    final access = place.summary.access;
    final accessRows = access == null
        ? const <Widget>[]
        : _accessRows(context, access);
    final hasHours = place.weeklyHours.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        if (accessRows.isNotEmpty) ...[
          KezinSectionHeader(
            title: l10n.eventPlaceAccessRules,
            description: asOf,
          ),
          KezinListGroup(children: accessRows),
        ],
        if (hasHours || accessRows.isEmpty)
          KezinSectionHeader(
            title: l10n.eventPlaceWeeklyHours,
            description: accessRows.isEmpty ? asOf : null,
          ),
        if (hasHours)
          KezinListGroup(
            children: [
              for (final days in placeWeekGroups(place.weeklyHours))
                KezinSettingsRow(
                  title: placeWeekdaysText(context, days),
                  value: days.intervals.isEmpty
                      ? l10n.eventPlaceDayClosed
                      : placeIntervalsText(days.intervals),
                  valueMaxLines: null,
                  accessory: KezinSettingsAccessory.none,
                ),
            ],
          )
        else if (accessRows.isEmpty)
          Text(
            l10n.eventPlaceHoursUnknown,
            style: context.kezinText.bodyMedium?.copyWith(
              color: context.kezinColors.onSurface,
            ),
          ),
      ],
    );
  }
}

/// The rows of the rules the catalog knows; an unknown rule has none.
List<KezinSettingsRow> _accessRows(BuildContext context, PlaceAccess access) {
  final l10n = context.l10n;
  final pass = access.passRequired;
  return [
    for (final (icon, title, value) in [
      (KezinIcons.plansOutline, l10n.eventPlaceSeason, access.seasonText),
      (KezinIcons.person, l10n.eventPlaceEntry, access.entryText),
      (
        KezinIcons.info,
        l10n.eventPlacePass,
        pass == null
            ? null
            : pass
            ? l10n.eventPlacePassNeeded
            : l10n.eventPlacePassNotNeeded,
      ),
    ])
      if (value != null && value.isNotEmpty)
        KezinSettingsRow(
          leadingIcon: icon,
          title: title,
          // Under the title: the rules are free text, often a sentence.
          description: value,
          accessory: KezinSettingsAccessory.none,
        ),
  ];
}
