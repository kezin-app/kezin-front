import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_map_point.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_facts.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_header.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_organizer.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_photos.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_where.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded event page (BRQ-01 AC2, FR-012, FR-054): photos, title and
/// labels, facts, description, organizer and "Where". It is read-only; the
/// action area under the content stays empty until Epics 104, 105 and 106
/// add Join, Share and the author actions.
class EventPageContent extends StatelessWidget {
  const EventPageContent({
    required this.event,
    this.mapLayerBuilder = openStreetMapLayer,
    this.onRoute,
    this.onAttributionTap,
    this.membersSection,
    super.key,
  });

  final EventPageDetail event;
  final EventMapLayerBuilder mapLayerBuilder;
  final ValueChanged<EventMapPoint>? onRoute;
  final VoidCallback? onAttributionTap;

  /// The members of the event, for its Organizer and participants only.
  final Widget? membersSection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final description = event.description;
    final organizer = event.organizer;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: KezinSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          EventPagePhotos(photos: event.photos, title: event.title),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KezinSpacing.spacing16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing20,
              children: [
                EventPageHeader(event: event),
                EventPageFacts(event: event),
                if (description != null && description.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: KezinSpacing.spacing8,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.eventPageAboutTitle,
                          style: text.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        description,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                if (organizer != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KezinSpacing.spacing12,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.eventPageOrganizerTitle,
                          style: text.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      EventPageOrganizer(organizer: organizer),
                    ],
                  ),
                ?membersSection,
                EventPageWhere(
                  event: event,
                  mapLayerBuilder: mapLayerBuilder,
                  onRoute: onRoute,
                  onAttributionTap: onAttributionTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
