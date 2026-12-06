import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/rules/can_invite_to_event.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// "Invite" in the app bar of the event page (BRQ-07 S4): opens the invite
/// screen by path. Needs a [ParticipationBloc] above it; hidden when
/// [canInviteToEvent] says no.
class EventInviteButton extends StatelessWidget {
  const EventInviteButton({
    required this.event,
    this.clock = DateTime.now,
    super.key,
  });

  final EventPageDetail event;

  /// The current time; replaced in tests.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ParticipationBloc, ParticipationState>(
        builder: (context, state) {
          if (!canInviteToEvent(event: event, mine: state.mine, now: clock())) {
            return const SizedBox.shrink();
          }
          return KezinButton(
            label: context.l10n.eventInvite,
            type: KezinButtonType.text,
            size: KezinButtonSize.small,
            expand: false,
            onPressed: () => unawaited(
              context.router.pushPath(
                ClientEventsPaths.inviteUsersOf(event.eventId),
              ),
            ),
          );
        },
      );
}
