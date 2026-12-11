import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_events/place_events_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_event_card.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// «Ближайшие встречи здесь» at the end of the place page (BRQ-04 R24,
/// AC31, AC32; Figma «Создать встречу здесь»): the upcoming events at the
/// place with their number. Takes no space, its own top gap included, while
/// there is nothing to list. Needs a [PlaceEventsBloc] above it.
class PlaceEventsSection extends StatelessWidget {
  const PlaceEventsSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PlaceEventsBloc, PlaceEventsState>(
        listenWhen: (previous, current) =>
            previous.saveFailureSerial != current.saveFailureSerial,
        listener: (context, state) => KezinSnackbar.show(
          context,
          message: state.failedToSave
              ? context.l10n.eventSaveFailedAdd
              : context.l10n.eventSaveFailedRemove,
        ),
        builder: (context, state) {
          if (state.events.isEmpty) return const SizedBox.shrink();
          final l10n = context.l10n;
          return Padding(
            padding: const EdgeInsets.only(top: KezinSpacing.spacing24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing24,
              children: [
                KezinSectionHeader(
                  title: l10n.eventPlaceEventsTitle,
                  description: l10n.eventPlaceUpcoming(state.total),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KezinSpacing.spacing12,
                  children: [
                    for (final event in state.events)
                      PlaceEventCard(
                        key: ValueKey(event.eventId),
                        event: event,
                        saved: state.saved[event.eventId] ?? event.isSaved,
                        onTap: () => unawaited(
                          context.router.pushPath(
                            ClientEventsPaths.eventPageOf(event.eventId),
                          ),
                        ),
                        onOrganizerTap: (userId) => unawaited(
                          context.router.pushPath(
                            ClientProfilePaths.publicProfileOf(userId),
                          ),
                        ),
                        onSaveChanged: (saved) =>
                            context.read<PlaceEventsBloc>().add(
                              PlaceEventsEvent.saveToggled(
                                event.eventId,
                                saved: saved,
                              ),
                            ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      );
}
