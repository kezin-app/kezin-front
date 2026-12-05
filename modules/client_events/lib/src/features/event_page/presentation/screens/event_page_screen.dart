import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/router/client_events_router.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_members/event_members_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_save/event_save_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_share/event_share_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/received_invitation/received_invitation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_page_links.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_action_bar.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_author_actions_bar.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_calendar_entry.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_chat_entry.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_invitation_notice.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_invite_button.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_members.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_menu.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_view.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_save_button.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_share_button.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/participation_effects.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The page of an event (BRQ-01 AC2, AC14, A20; BRQ-03 A8; BRQ-14 S3),
/// opened by the `EventRouteContract` for guests and users alike. Its action
/// area (Epic 104) follows the viewer: a guest meets the auth wall with the
/// pending action, a signed-in viewer joins, requests, waits or leaves.
@RoutePage()
class EventPageScreen extends StatelessWidget implements AutoRouteWrapper {
  const EventPageScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<EventPageBloc>(param1: eventId)
              ..add(const EventPageEvent.started()),
      ),
      BlocProvider(
        create: (context) => context.di<EventSaveBloc>(param1: eventId),
      ),
      BlocProvider(
        create: (context) => context.di<ParticipationBloc>(
          param1: eventId,
          param2: context.read<BeforeFirstJoinGate>(),
        ),
      ),
      BlocProvider(
        create: (context) => context.di<EventShareBloc>(param1: eventId),
      ),
      BlocProvider(
        create: (context) =>
            context.di<ReceivedInvitationBloc>(param1: eventId),
      ),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => ParticipationEffects(
    child: Scaffold(
      appBar: KezinAppBar(
        title: context.l10n.eventPageTitle,
        onBack: () => unawaited(context.router.maybePop()),
        actions: [
          EventSaveButton(
            onGuestTap: () => _signInFor(
              context,
              PendingAction(
                type: PendingAction.saveEventType,
                eventId: eventId,
              ),
            ),
          ),
          BlocBuilder<EventPageBloc, EventPageState>(
            buildWhen: (previous, current) => previous.event != current.event,
            builder: (context, state) {
              final event = state.event;
              return event == null
                  ? const SizedBox.shrink()
                  : EventInviteButton(event: event);
            },
          ),
          const EventShareButton(),
          EventPageMenu(eventId: eventId),
        ],
      ),
      body: EventPageView(
        onBack: () => unawaited(context.router.maybePop()),
        onRoute: (point) => unawaited(openRoute(point)),
        onAttributionTap: () => unawaited(openMapAttribution()),
        membersBuilder: (context, event) => BlocProvider(
          key: ValueKey('members-${event.eventId}'),
          create: (context) =>
              context.di<EventMembersBloc>(param1: event.eventId)
                ..add(const EventMembersEvent.started()),
          child: const EventPageMembers(),
        ),
        actionBuilder: (context, event) {
          final bar = EventActionBar(
            event: event,
            onGuestAction: () => _signInFor(
              context,
              PendingAction(
                type: PendingAction.joinEventType,
                eventId: eventId,
              ),
            ),
            onAppeal: (decisionId) => context.openClientRoute(
              AppealRouteContract(
                appealCaseId: decisionId,
                subject: AppealSubject.automatedDecision,
              ),
            ),
            onShowQr: _opener(context, EventQrRouteContract(eventId)),
            onScanQr: _opener(context, EventScannerRouteContract(eventId)),
            onCheckOff: _opener(context, EventCheckOffRouteContract(eventId)),
          );
          // The author's menu sits under the Organizer's attendance actions;
          // only the lower bar keeps the bottom safe area.
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EventInvitationNotice(event: event),
              EventChatEntry(event: event),
              EventCalendarEntry(event: event),
              if (EventAuthorActionsBar.isShownFor(event)) ...[
                MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: bar,
                ),
                EventAuthorActionsBar(
                  event: event,
                  onEdit: () => unawaited(_edit(context)),
                  onCancel: () => unawaited(_cancel(context)),
                  onParticipants: () => unawaited(
                    context.router.push(
                      EventOrganizerRoute(
                        eventId: eventId,
                        startAt: event.startAt,
                      ),
                    ),
                  ),
                  onDuplicate: _opener(
                    context,
                    DuplicateEventRouteContract(eventId),
                  ),
                ),
              ] else
                bar,
            ],
          );
        },
      ),
    ),
  );

  /// The opener of [contract], or null while the client app registers none
  /// (the Organizer's actions of Epic 108 appear with their screens).
  VoidCallback? _opener(BuildContext context, ClientRouteContract contract) =>
      context.read<ClientRouteRegistry>().canOpen(contract)
      ? () => context.openClientRoute(contract)
      : null;

  /// Opens the form with the event's values; a saved edit reloads the page
  /// (BRQ-04 S2, A16).
  Future<void> _edit(BuildContext context) async {
    final bloc = context.read<EventPageBloc>();
    final saved = await context.router.push<bool>(
      EventEditorRoute(ownerId: '', eventId: eventId),
    );
    if (saved ?? false) bloc.add(const EventPageEvent.retried());
  }

  /// Asks for a reason and cancels; the page reloads and shows the cancelled
  /// state (BRQ-04 S3, A10).
  Future<void> _cancel(BuildContext context) async {
    final bloc = context.read<EventPageBloc>();
    final counted = await context.router.push<bool>(
      EventCancelRoute(eventId: eventId),
    );
    if (counted == null || !context.mounted) return;
    KezinSnackbar.show(
      context,
      message: counted
          ? context.l10n.eventCancelDone
          : context.l10n.eventCancelNotCounted,
      tone: KezinSnackbarTone.success,
    );
    bloc.add(const EventPageEvent.retried());
  }

  /// A guest taps Join or Save: the sign-in flow opens with the pending
  /// [action] (BRQ-01 S2, AC4). The flow stacks under the pages above the
  /// shell, so the page closes; after sign-in the same event opens again.
  void _signInFor(BuildContext context, PendingAction action) {
    final router = context.router;
    context.openSignInFor(action);
    unawaited(router.maybePop());
  }
}
