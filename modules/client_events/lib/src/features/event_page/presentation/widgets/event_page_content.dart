import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_header.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_organizer.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_where.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_page_header_labels.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_facts.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_reportable_photos.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The loaded event page (BRQ-01 AC2, FR-012, FR-054): photos, title and
/// labels, facts, organizer, description and "Where". It is read-only; the
/// action area under the content stays empty until Epics 104, 105 and 106
/// add Join, Share and the author actions.
class EventPageContent extends StatelessWidget {
  const EventPageContent({
    required this.event,
    this.onRoute,
    this.memberActions,
    this.membersSection,
    super.key,
  });

  final EventPageDetail event;
  final ValueChanged<EventMapPoint>? onRoute;

  /// The chat and calendar rows, for its Organizer and participants only.
  final Widget? memberActions;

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
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing16,
        vertical: KezinSpacing.spacing24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          EventPageHeader(
            title: event.title,
            labels: eventHeaderLabels(context, event),
            notes: eventHeaderNotes(context, event),
          ),
          EventPageFacts(event: event),
          ?memberActions,
          if (organizer != null)
            EventPageOrganizer(
              organizer: organizer,
              // A guest is sent to the registration wall by the route
              // guard (BRQ-02 AC13).
              onTap: organizer.isDeleted
                  ? null
                  : () => unawaited(
                      context.router.pushPath(
                        ClientProfilePaths.publicProfileOf(organizer.userId),
                      ),
                    ),
            ),
          if (description != null && description.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing24,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.eventPageAboutTitle,
                    style: text.titleLarge?.copyWith(color: scheme.onSurface),
                  ),
                ),
                Text(
                  description,
                  style: text.bodyMedium?.copyWith(color: scheme.onSurface),
                ),
              ],
            ),
          EventPageReportablePhotos(photos: event.photos, title: event.title),
          EventPageWhere(
            location: event.location,
            meetingPoint: event.meetingPoint,
            place: event.place,
            onRoute: onRoute,
          ),
          ?membersSection,
        ],
      ),
    );
  }
}
