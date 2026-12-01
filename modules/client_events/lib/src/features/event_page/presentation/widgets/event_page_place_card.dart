import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_catalog_place.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_map_point.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_place_hours.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_media.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_page_format.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The catalog place of the event: cover, name, kind, address and the hours
/// of the event date with the date of the last check (BRQ-04 S7 step 6,
/// AC18, R14). The hours are informational.
class EventPagePlaceCard extends StatelessWidget {
  const EventPagePlaceCard({required this.place, this.address, super.key});

  final EventCatalogPlace place;
  final EventMapPoint? address;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final cover = eventImageProvider(
      context,
      place.cover,
      logicalWidth: MediaQuery.sizeOf(context).width,
    );
    final kind = place.kindLabel;
    final address = this.address;
    final hours = place.hours;
    final accessNote = hours?.accessNote;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLowest,
          shape: KezinShape.shapeLarge.copyWith(
            side: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        child: ClipRRect(
          borderRadius: KezinShape.radiusLarge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (cover != null)
                KezinImage(
                  image: cover,
                  ratio: KezinImageRatio.sixteenNine,
                  alt: place.cover?.altText,
                ),
              Padding(
                padding: const EdgeInsets.all(KezinSpacing.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: KezinSpacing.spacing4,
                  children: [
                    Text(
                      place.name,
                      style: text.titleMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    if (kind != null && kind.isNotEmpty)
                      Text(
                        kind,
                        style: text.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (address != null)
                      Text(
                        address.address,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (hours != null)
                      Text(
                        _hoursText(context, hours),
                        style: text.labelMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    if (accessNote != null && accessNote.isNotEmpty)
                      Text(
                        accessNote,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Open 10:00–18:00 · as of Nov 12", "Closed on this date" or "Hours not
/// specified". Never "checked": the hours are as of a date (BRQ-04 R14).
String _hoursText(BuildContext context, EventPlaceHours hours) {
  final l10n = context.l10n;
  final base = hours.isClosed
      ? l10n.eventPagePlaceHoursClosed
      : hours.intervals.isEmpty
      ? l10n.eventPagePlaceHoursUnknown
      : l10n.eventPagePlaceHoursOpen(hoursIntervalsText(hours.intervals));
  final checkedAt = hours.checkedAt;
  return checkedAt == null
      ? base
      : l10n.eventPagePlaceHoursAsOf(base, checkedAt);
}
