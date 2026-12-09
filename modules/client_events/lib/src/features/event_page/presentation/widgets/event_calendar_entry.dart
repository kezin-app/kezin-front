import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_calendar/event_calendar_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// "Add to calendar" of the event page (BRQ-08 S3, A8, AC8, AC9): for the
/// Organizer and a joined participant of a Published event that has not
/// ended. Opens the OS calendar dialog; when nothing was saved (closed, or
/// calendar access denied) a snackbar explains how to allow access, and the
/// page goes on as before. Needs a [ParticipationBloc] above it.
class EventCalendarEntry extends StatelessWidget {
  const EventCalendarEntry({required this.event, super.key});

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
          final end = event.endAt;
          final open =
              event.state == EventLifecycle.published &&
              event.startAt != null &&
              end != null &&
              end.isAfter(DateTime.now());
          if (!isMember || !open) return const SizedBox.shrink();
          return BlocProvider(
            create: (context) => context.di<EventCalendarBloc>(),
            child: _CalendarButton(event: event),
          );
        },
      );
}

class _CalendarButton extends StatelessWidget {
  const _CalendarButton({required this.event});

  final EventPageDetail event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<EventCalendarBloc, EventCalendarState>(
      listenWhen: (previous, current) =>
          previous.outcomeSerial != current.outcomeSerial,
      listener: (context, state) => KezinSnackbar.show(
        context,
        message: state.added
            ? l10n.eventCalendarAdded
            : l10n.eventCalendarNotAdded,
        tone: state.added
            ? KezinSnackbarTone.success
            : KezinSnackbarTone.neutral,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          KezinSpacing.spacing16,
          KezinSpacing.spacing12,
          KezinSpacing.spacing16,
          0,
        ),
        child: BlocBuilder<EventCalendarBloc, EventCalendarState>(
          builder: (context, state) => KezinButton(
            label: l10n.eventCalendarAdd,
            type: KezinButtonType.outlined,
            loading: state.running,
            onPressed: () => context.read<EventCalendarBloc>().add(
              EventCalendarEvent.pressed(
                event: event,
                languageCode: Localizations.localeOf(context).languageCode,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
