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
      body: const SafeArea(child: _PeopleTabs()),
    ),
  );
}

/// Requests · Participants · Waitlist with their counts. It opens on the
/// participants, or on the requests when some wait for a decision; after
/// that the Organizer picks the tab.
class _PeopleTabs extends StatefulWidget {
  const _PeopleTabs();

  @override
  State<_PeopleTabs> createState() => _PeopleTabsState();
}

class _PeopleTabsState extends State<_PeopleTabs> {
  static const int _requestsTab = 0;
  static const int _participantsTab = 1;

  int _tab = _participantsTab;

  /// The first tab is settled: by the first loaded requests or by a tap.
  bool _settled = false;

  void _select(int index) => setState(() {
    _tab = index;
    _settled = true;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final requests = context.select<JoinRequestsBloc, int>(
      (bloc) => bloc.state.requests.length,
    );
    final participants = context.select<RosterBloc, int>(
      (bloc) => bloc.state.entries.length,
    );
    final waitlist = context.select<WaitlistBloc, int>(
      (bloc) => bloc.state.entries.length,
    );
    return BlocListener<JoinRequestsBloc, JoinRequestsState>(
      listenWhen: (previous, current) =>
          !_settled && current.status is SuccessStateStatus,
      listener: (context, state) =>
          _select(state.requests.isEmpty ? _tab : _requestsTab),
      child: Column(
        children: [
          KezinTabs(
            tabs: [
              KezinTab(label: _counted(l10n.eventRequestsTab, requests)),
              KezinTab(label: _counted(l10n.eventRosterTab, participants)),
              KezinTab(label: _counted(l10n.eventWaitlistTab, waitlist)),
            ],
            selectedIndex: _tab,
            onChanged: _select,
            semanticLabel: l10n.eventOrganizerTitle,
          ),
          Expanded(
            child: IndexedStack(
              index: _tab,
              sizing: StackFit.expand,
              children: const [
                _TabPage(child: JoinRequestsSection()),
                _TabPage(child: RosterSection()),
                _TabPage(child: WaitlistSection()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _counted(String label, int count) =>
      count == 0 ? label : '$label $count';
}

class _TabPage extends StatelessWidget {
  const _TabPage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(KezinSpacing.spacing16),
    child: child,
  );
}
