import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_media.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The organizer block: avatar, name, public stats and the Commercial
/// badge. It is not tappable: guests never reach a profile from here
/// (BRQ-03 AC10) and no profile request is made.
class EventPageOrganizer extends StatelessWidget {
  const EventPageOrganizer({required this.organizer, super.key});

  final EventOrganizerInfo organizer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final rate = organizer.attendanceRatePercent;
    final attendance = l10n.eventPageOrganizerAttendance(
      rate == null
          ? l10n.eventPageOrganizerAttendanceNone
          : l10n.eventPageOrganizerAttendanceValue(rate),
    );
    final stats = [
      l10n.eventPageOrganizerCreated(organizer.eventsCreated),
      l10n.eventPageOrganizerAttended(organizer.eventsAttended),
      attendance,
    ].join(' · ');
    return Semantics(
      container: true,
      child: Row(
        spacing: KezinSpacing.spacing16,
        children: [
          KezinAvatar(
            size: KezinAvatarSize.large,
            image: eventImageProvider(
              context,
              organizer.avatar,
              logicalWidth: KezinAvatarSize.large.dimension,
            ),
            name: organizer.name,
            excludeFromSemantics: true,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing4,
              children: [
                Text(
                  l10n.eventPageOrganizerNameRole(organizer.name),
                  style: text.titleSmall?.copyWith(color: scheme.onSurface),
                ),
                Text(
                  stats,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (organizer.isCommercial)
                  KezinStatusLabel(label: l10n.eventPageCommercial),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
