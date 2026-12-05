import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One place card of the picker (BRQ-04 S7.2): photo, name, kind, district,
/// address, the hours of the event date or the access rule, a short
/// description and the number of upcoming meetups.
class PlaceTile extends StatelessWidget {
  const PlaceTile({required this.place, required this.onTap, super.key});

  final PlaceSummary place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final kind = [
      place.kindLabel,
      place.district,
    ].whereType<String>().where((part) => part.isNotEmpty).join(' · ');
    final checked = placeCheckedText(context, place);
    return KezinCard(
      onTap: onTap,
      semanticLabel: place.name,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing8,
        children: [
          KezinImage(
            ratio: KezinImageRatio.sixteenNine,
            image: placeImage(context, place.coverUrl, logicalWidth: 400),
            alt: place.coverAlt ?? place.name,
          ),
          Text(place.name, style: context.kezinTextEmphasized.titleMedium),
          if (kind.isNotEmpty) Text(kind, style: text.bodyMedium),
          Text(place.addressText, style: text.bodyMedium),
          Text(placeHoursText(context, place), style: text.bodyMedium),
          if (checked != null) Text(checked, style: text.bodySmall),
          if (place.shortDescription case final description?)
            Text(description, style: text.bodyMedium),
          Text(
            l10n.eventPlaceUpcoming(place.upcomingEvents),
            style: text.labelMedium,
          ),
        ],
      ),
    );
  }
}
