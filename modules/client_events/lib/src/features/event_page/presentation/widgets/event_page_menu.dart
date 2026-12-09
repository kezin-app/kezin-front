import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/rules/can_invite_to_event.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_share/event_share_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The "More" action of the event page app bar (the bar holds two actions at
/// most): "Share" (BRQ-07 S1, guests and users alike), "Invite" (BRQ-07 S4,
/// when [canInviteToEvent] allows it) and "Report" (BRQ-11 S1, A6; not
/// offered to the event's own organizer). It shows once the page loaded.
/// Needs an [EventPageBloc], an [EventShareBloc] and a [ParticipationBloc]
/// above it; the answers of "Share" are shown by `EventShareEffects`.
class EventPageMenu extends StatelessWidget {
  const EventPageMenu({
    required this.eventId,
    this.clock = DateTime.now,
    super.key,
  });

  final String eventId;

  /// The current time; replaced in tests.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final event = context.select<EventPageBloc, EventPageDetail?>(
      (bloc) => bloc.state.event,
    );
    final mine = context.select<ParticipationBloc, ParticipationState>(
      (bloc) => bloc.state,
    );
    if (event == null) return const SizedBox.shrink();
    final isOrganizer =
        event.isOrganizerView ||
        mine.mine?.relation == ParticipationRelation.organizer;
    final l10n = context.l10n;
    return Builder(
      builder: (anchor) => KezinIconButton(
        icon: KezinIcons.moreVert,
        semanticLabel: l10n.eventPageMenu,
        type: KezinButtonType.text,
        onPressed: () => KezinMenu.show(
          anchor,
          items: [
            KezinMenuItem(
              label: l10n.eventShare,
              onSelected: () => anchor.read<EventShareBloc>().add(
                EventShareEvent.pressed(
                  title: event.title,
                  isGuest: event.isGuestView,
                  languageCode: Localizations.localeOf(
                    anchor,
                  ).languageCode,
                  categoryId: event.categoryId,
                  eventType: event.eventType,
                ),
              ),
            ),
            if (canInviteToEvent(event: event, mine: mine.mine, now: clock()))
              KezinMenuItem(
                label: l10n.eventInvite,
                onSelected: () => unawaited(
                  anchor.router.pushPath(
                    ClientEventsPaths.inviteUsersOf(event.eventId),
                  ),
                ),
              ),
            if (!isOrganizer)
              KezinMenuItem(
                label: l10n.eventPageReport,
                onSelected: () => unawaited(
                  anchor.router.pushPath(
                    ClientSafetyPaths.reportOf(
                      kind: ReportTargetKind.event.name,
                      targetId: eventId,
                      subject: event.title,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
