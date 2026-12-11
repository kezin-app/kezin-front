import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// One place card of the picker (BRQ-04 S7.2): the shared location card with
/// photo, kind, district and address, the hours of the event date or the
/// access rule with the date they were last checked, a short description
/// and the number of upcoming meetups.
class PlaceTile extends StatelessWidget {
  const PlaceTile({
    required this.place,
    this.eventAt,
    this.onTap,
    this.selected = false,
    super.key,
  });

  final PlaceSummary place;

  /// The event start: the hours are named with its date.
  final DateTime? eventAt;

  /// Opens the place; null for the chosen place of the «Где» sheet.
  final VoidCallback? onTap;

  /// The place is the chosen Event Location.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final address = [
      place.district,
      place.addressText,
    ].whereType<String>().where((part) => part.isNotEmpty).join(' · ');
    final hours = [
      placeHoursDateText(context, place, eventAt),
      placeHoursText(context, place),
      placeCheckedText(context, place),
    ].whereType<String>().join(' · ');
    return KezinLocationCard(
      title: place.name,
      activityLabel: context.l10n.eventPlaceMeetupsHere(place.upcomingEvents),
      kindLabel: place.kindLabel,
      cover: placeImage(context, place.coverUrl, logicalWidth: 400),
      coverAlt: place.coverAlt ?? place.name,
      address: address.isEmpty ? null : address,
      hours: hours,
      description: place.shortDescription,
      selected: selected,
      onTap: onTap,
    );
  }
}
