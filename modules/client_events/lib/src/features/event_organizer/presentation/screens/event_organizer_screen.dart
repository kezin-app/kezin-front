import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/join_requests/join_requests_bloc.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/roster/roster_bloc.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/waitlist/waitlist_bloc.dart';
import 'package:client_events/src/features/event_organizer/presentation/widgets/join_requests_section.dart';
import 'package:client_events/src/features/event_organizer/presentation/widgets/roster_section.dart';
import 'package:client_events/src/features/event_organizer/presentation/widgets/waitlist_section.dart';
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

  @override
  Widget build(BuildContext context) => Scaffold(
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
          children: [JoinRequestsSection(), RosterSection(), WaitlistSection()],
        ),
      ),
    ),
  );
}
