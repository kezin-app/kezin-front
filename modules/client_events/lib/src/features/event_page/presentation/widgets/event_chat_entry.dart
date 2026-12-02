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
/// chat through the [ChatRouteContract]. Needs a [ParticipationBloc] above it.
class EventChatEntry extends StatelessWidget {
  const EventChatEntry({required this.event, super.key});

  final EventPageDetail event;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ParticipationBloc, ParticipationState>(
        builder: (context, state) {
          final relation =
              state.mine?.relation ??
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
            EventLifecycle.other => false,
          };
          if (!isMember || !hasChat) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              KezinSpacing.spacing16,
              KezinSpacing.spacing12,
              KezinSpacing.spacing16,
              0,
            ),
            child: KezinButton(
              label: context.l10n.eventPageChatEntry,
              type: KezinButtonType.outlined,
              onPressed: () =>
                  context.openClientRoute(ChatRouteContract(event.eventId)),
            ),
          );
        },
      );
}
