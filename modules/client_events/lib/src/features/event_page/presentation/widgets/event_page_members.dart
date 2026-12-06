import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_members/event_members_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_media.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Participants" of an event for its Organizer and joined participants
/// (BRQ-05 S6 step 2, R11, AC13): display name and avatar of each person;
/// tapping one opens their profile by path. It shows
/// only what the server returns. Needs an [EventMembersBloc] above it.
class EventPageMembers extends StatelessWidget {
  const EventPageMembers({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    return BlocBuilder<EventMembersBloc, EventMembersState>(
      builder: (context, state) {
        final failure = switch (state.status) {
          ErrorStateStatus(:final failure) => failure,
          _ => null,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing8,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.eventMembersTitle,
                style: text.titleMedium?.copyWith(color: scheme.onSurface),
              ),
            ),
            for (final member in state.members)
              KezinParticipantRow(
                role: member.isOrganizer
                    ? KezinParticipantRole.organizer
                    : KezinParticipantRole.joined,
                name: member.name,
                caption: member.isOrganizer ? l10n.eventMembersOrganizer : null,
                avatar: eventImageProvider(
                  context,
                  member.avatar,
                  logicalWidth: KezinAvatarSize.medium.dimension,
                ),
                onTap: member.isDeleted
                    ? null
                    : () => unawaited(
                        context.router.pushPath(
                          ClientProfilePaths.publicProfileOf(member.userId),
                        ),
                      ),
              ),
            if (state.status.isLoading)
              Text(
                l10n.eventMembersLoading,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            if (failure != null) ...[
              Text(
                failure.messageTextOrDefault(context),
                style: text.bodyMedium?.copyWith(color: scheme.error),
              ),
              KezinButton(
                label: l10n.eventPageRetry,
                type: KezinButtonType.text,
                expand: false,
                onPressed: () => context.read<EventMembersBloc>().add(
                  state.members.isEmpty
                      ? const EventMembersEvent.started()
                      : const EventMembersEvent.moreRequested(),
                ),
              ),
            ],
            if (state.hasNext && !state.status.isLoading && failure == null)
              KezinButton(
                label: l10n.eventMembersShowMore,
                type: KezinButtonType.text,
                expand: false,
                onPressed: () => context.read<EventMembersBloc>().add(
                  const EventMembersEvent.moreRequested(),
                ),
              ),
          ],
        );
      },
    );
  }
}
