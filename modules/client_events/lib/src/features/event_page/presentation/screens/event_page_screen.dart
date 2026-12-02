import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_page_links.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_action_bar.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_view.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/participation_effects.dart';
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
        create: (context) => context.di<ParticipationBloc>(
          param1: eventId,
          param2: context.read<BeforeFirstJoinGate>(),
        ),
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
      ),
      body: EventPageView(
        onBack: () => unawaited(context.router.maybePop()),
        onRoute: (point) => unawaited(openRoute(point)),
        onAttributionTap: () => unawaited(openMapAttribution()),
        actionBuilder: (context, event) => EventActionBar(
          event: event,
          onGuestAction: () => _signInFor(context),
          onAppeal: (decisionId) => context.openClientRoute(
            AppealRouteContract(appealCaseId: decisionId),
          ),
          onShowQr: _opener(context, EventQrRouteContract(eventId)),
        ),
      ),
    ),
  );

  /// The opener of [contract], or null while the client app registers none
  /// (the Organizer's actions of Epic 108 appear with their screens).
  VoidCallback? _opener(BuildContext context, ClientRouteContract contract) =>
      context.read<ClientRouteRegistry>().canOpen(contract)
      ? () => context.openClientRoute(contract)
      : null;

  /// A guest taps Join: the sign-in flow opens with the pending `join` action
  /// (BRQ-01 S2, AC4). The flow stacks under the pages above the shell, so
  /// the page closes; after sign-in the same event opens again.
  void _signInFor(BuildContext context) {
    final router = context.router;
    context.openSignInFor(
      PendingAction(type: PendingAction.joinEventType, eventId: eventId),
    );
    unawaited(router.maybePop());
  }
}
