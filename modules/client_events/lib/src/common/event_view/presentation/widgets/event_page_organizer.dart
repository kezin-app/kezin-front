import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/common/event_view/presentation/helpers/event_media.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The organizer block: avatar, name, public stats and the Commercial
/// badge. With [onTap] the whole block is one action: the event page opens
/// the organizer's profile, and a guest meets the registration wall
/// (BRQ-02 S1 step 3, AC13; BRQ-03 A6). The editor preview passes none.
class EventPageOrganizer extends StatelessWidget {
  const EventPageOrganizer({required this.organizer, this.onTap, super.key});

  final EventOrganizerInfo organizer;
  final VoidCallback? onTap;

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
    final onTap = this.onTap;
    final content = Row(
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
    );
    // The action is one button named by the block's text; without it the
    // block is one plain semantics node.
    return onTap == null
        ? Semantics(container: true, child: content)
        : KezinPressable(onPressed: onTap, child: content);
  }
}
