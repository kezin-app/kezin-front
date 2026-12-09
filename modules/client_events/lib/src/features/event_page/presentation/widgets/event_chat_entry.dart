import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The "Chat" entry of the event page (BRQ-09 S1, A1, A2): only for the
/// Organizer and a joined participant of a Published, Completed or Cancelled
/// event. A waitlisted or pending viewer and a non-member see none. Opens the
/// chat by path. Needs a [ParticipationBloc] above it.
class EventChatEntry extends StatelessWidget {
  const EventChatEntry({required this.event, super.key});

  final EventPageDetail event;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ParticipationBloc, ParticipationState>(
        builder: (context, state) {
          final relation = event.isOrganizerView
              ? ParticipationRelation.organizer
              : state.mine?.relation ??
                    (event.viewer?.participationStatus == 'going'
                        ? ParticipationRelation.going
                        : ParticipationRelation.none);
          final isMember =
              relation == ParticipationRelation.going ||
              relation == ParticipationRelation.organizer;
          final hasChat = switch (event.state) {
            EventLifecycle.published ||
            EventLifecycle.completed ||
            EventLifecycle.cancelled => true,
            _ => false,
          };
          if (!isMember || !hasChat) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              KezinSpacing.spacing16,
              KezinSpacing.spacing12,
              KezinSpacing.spacing16,
              0,
            ),
            child: _UnreadCount(
              eventId: event.eventId,
              builder: (context, unread) => KezinButton(
                label: unread > 0
                    ? context.l10n.eventPageChatEntryUnread(
                        unread > 99 ? '99+' : '$unread',
                      )
                    : context.l10n.eventPageChatEntry,
                type: KezinButtonType.outlined,
                onPressed: () => unawaited(
                  context.router.pushPath(
                    ClientChatsPaths.chatOf(event.eventId),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// Builds [builder] with the unread count of the event's chat from the
/// [ChatUnreadTracker] the chat module feeds (BRQ-09 AC11); zero while no
/// tracker is registered or the count is unknown.
class _UnreadCount extends StatelessWidget {
  const _UnreadCount({required this.eventId, required this.builder});

  final String eventId;
  final Widget Function(BuildContext context, int unread) builder;

  @override
  Widget build(BuildContext context) {
    if (!context.di.isRegistered<ChatUnreadTracker>()) {
      return builder(context, 0);
    }
    final tracker = context.di<ChatUnreadTracker>();
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) => builder(context, tracker.countFor(eventId) ?? 0),
    );
  }
}
