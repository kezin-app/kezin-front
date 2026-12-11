import 'dart:async';

import 'package:auto_route/auto_route.dart';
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

/// "Chat" and "Add to calendar" of the event page, as rows of the page: the
/// bar at the bottom keeps only what the viewer does now (BRQ-08 S3, BRQ-09
/// S1). Only the Organizer and a joined participant see them; without a row
/// the group takes no space. Needs a [ParticipationBloc] above it.
///
/// * Chat (BRQ-09 S1, A1, A2): on a Published, Completed or Cancelled event;
///   opens the chat by path.
/// * Calendar (BRQ-08 S3, A8, AC8, AC9): on a Published event that has not
///   ended.
class EventMemberActions extends StatelessWidget {
  const EventMemberActions({required this.event, super.key});

  final EventPageDetail event;

  bool get _hasChat => switch (event.state) {
    EventLifecycle.published ||
    EventLifecycle.completed ||
    EventLifecycle.cancelled => true,
    _ => false,
  };

  bool get _canAddToCalendar {
    final end = event.endAt;
    return event.state == EventLifecycle.published &&
        event.startAt != null &&
        end != null &&
        end.isAfter(DateTime.now());
  }

  /// Whether the viewer may see any row: the page leaves no gap otherwise.
  static bool isShownFor(EventPageDetail event, ParticipationState state) {
    final actions = EventMemberActions(event: event);
    return actions._isMember(state) &&
        (actions._hasChat || actions._canAddToCalendar);
  }

  bool _isMember(ParticipationState state) {
    final relation = event.isOrganizerView
        ? ParticipationRelation.organizer
        : state.mine?.relation ??
              (event.viewer?.participationStatus == 'going'
                  ? ParticipationRelation.going
                  : ParticipationRelation.none);
    return relation == ParticipationRelation.going ||
        relation == ParticipationRelation.organizer;
  }

  @override
  Widget build(BuildContext context) => KezinListGroup(
    rounded: true,
    children: [
      if (_hasChat) _ChatRow(eventId: event.eventId),
      if (_canAddToCalendar)
        BlocProvider(
          create: (context) => context.di<EventCalendarBloc>(),
          child: _CalendarRow(event: event),
        ),
    ],
  );
}

/// The chat with its unread count from the [ChatUnreadTracker] the chat
/// module feeds (BRQ-09 AC11); no count while no tracker is registered or
/// the count is unknown.
class _ChatRow extends StatelessWidget {
  const _ChatRow({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    if (!context.di.isRegistered<ChatUnreadTracker>()) {
      return _ChatRowContent(eventId: eventId, unread: 0);
    }
    final tracker = context.di<ChatUnreadTracker>();
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) => _ChatRowContent(
        eventId: eventId,
        unread: tracker.countFor(eventId) ?? 0,
      ),
    );
  }
}

class _ChatRowContent extends StatelessWidget {
  const _ChatRowContent({required this.eventId, required this.unread});

  final String eventId;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinSettingsRow(
      title: unread > 0
          ? l10n.eventPageChatEntryUnread(unread > 99 ? '99+' : '$unread')
          : l10n.eventPageChatEntry,
      leadingIcon: KezinIcons.chatsOutline,
      onTap: () =>
          unawaited(context.router.pushPath(ClientChatsPaths.chatOf(eventId))),
    );
  }
}

/// Opens the OS calendar dialog; when nothing was saved (closed, or calendar
/// access denied) a snackbar explains how to allow access, and the page goes
/// on as before. Needs an [EventCalendarBloc] above it.
class _CalendarRow extends StatelessWidget {
  const _CalendarRow({required this.event});

  final EventPageDetail event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<EventCalendarBloc, EventCalendarState>(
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
      builder: (context, state) => KezinSettingsRow(
        title: l10n.eventCalendarAdd,
        leadingIcon: KezinIcons.plansOutline,
        loading: state.running,
        onTap: () => context.read<EventCalendarBloc>().add(
          EventCalendarEvent.pressed(
            event: event,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
        ),
      ),
    );
  }
}
