import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request_outcome.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/join_requests/join_requests_bloc.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/roster/roster_bloc.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/waitlist/waitlist_bloc.dart';
import 'package:client_events/src/features/event_organizer/presentation/widgets/join_requests_section.dart';
import 'package:client_events/src/features/event_organizer/presentation/widgets/roster_section.dart';
import 'package:client_events/src/features/event_organizer/presentation/widgets/waitlist_section.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The organizer's view of the people of an own event (BRQ-05 S2, S4): join
/// requests to approve or decline (105.8), who confirmed with the release of
/// unconfirmed seats and the waitlist with promotion (105.9). Opened from the
/// event page.
@RoutePage()
class EventOrganizerScreen extends StatelessWidget implements AutoRouteWrapper {
  const EventOrganizerScreen({
    @PathParam() required this.eventId,
    this.startAt,
    super.key,
  });

  final String eventId;

  /// The event start; releasing opens 2 hours before it (BRQ-05 R8).
  final DateTime? startAt;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<JoinRequestsBloc>(param1: eventId)
              ..add(const JoinRequestsEvent.started()),
      ),
      BlocProvider(
        create: (context) =>
            context.di<RosterBloc>(param1: eventId, param2: startAt)
              ..add(const RosterEvent.started()),
      ),
      BlocProvider(
        create: (context) =>
            context.di<WaitlistBloc>(param1: eventId)
              ..add(const WaitlistEvent.started()),
      ),
    ],
    child: this,
  );

  /// The three lists describe one event, so a change in one reaches the
  /// others at once (BRQ-05 A5, S4 step 3, R8): an approval puts the person
  /// on the roster or at the top of the waitlist, a release moves people to
  /// the waitlist, a promotion moves one to the roster.
  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<JoinRequestsBloc, JoinRequestsState>(
        listenWhen: (previous, current) =>
            current.notice != null && previous.notice != current.notice,
        listener: (context, state) {
          final outcome = state.notice?.decision.outcome;
          if (outcome == JoinRequestOutcome.going) {
            context.read<RosterBloc>().add(const RosterEvent.started());
          } else if (outcome == JoinRequestOutcome.waitlisted) {
            context.read<WaitlistBloc>().add(const WaitlistEvent.started());
          }
        },
      ),
      BlocListener<RosterBloc, RosterState>(
        listenWhen: (previous, current) =>
            previous.releaseStatus != current.releaseStatus &&
            current.releaseStatus is SuccessStateStatus,
        listener: (context, state) =>
            context.read<WaitlistBloc>().add(const WaitlistEvent.started()),
      ),
      BlocListener<WaitlistBloc, WaitlistState>(
        listenWhen: (previous, current) =>
            previous.promoteStatus != current.promoteStatus &&
            current.promoteStatus is SuccessStateStatus,
        listener: (context, state) =>
            context.read<RosterBloc>().add(const RosterEvent.started()),
      ),
    ],
    child: Scaffold(
      appBar: KezinAppBar(
        title: context.l10n.eventOrganizerTitle,
        onBack: () => unawaited(context.router.maybePop()),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(KezinSpacing.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing24,
            children: [
              JoinRequestsSection(),
              RosterSection(),
              WaitlistSection(),
            ],
          ),
        ),
      ),
    ),
  );
}
