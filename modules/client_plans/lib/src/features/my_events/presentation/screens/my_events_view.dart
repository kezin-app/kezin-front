import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/my_events_list/my_events_list_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/saved_events/saved_events_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/widgets/my_events_section_list.dart';
import 'package:client_plans/src/features/my_events/presentation/widgets/saved_events_list.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The content of the My events tab for a signed-in user (BRQ-08 S1): the
/// "Upcoming", "Past" and "Saved" lists under tabs (Q-SAVE). The client app
/// places it in the tab and passes [onFindEvent], which switches to the
/// feed.
class MyEventsView extends StatefulWidget {
  const MyEventsView({
    required this.ownerId,
    required this.onFindEvent,
    super.key,
  });

  /// The signed-in user (for the Draft on this device).
  final String ownerId;
  final VoidCallback onFindEvent;

  @override
  State<MyEventsView> createState() => _MyEventsViewState();
}

class _MyEventsViewState extends State<MyEventsView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          KezinTabs(
            tabs: [
              KezinTab(label: l10n.planTabUpcoming),
              KezinTab(label: l10n.planTabPast),
              KezinTab(label: l10n.planTabSaved),
            ],
            selectedIndex: _tab,
            onChanged: (index) => setState(() => _tab = index),
            semanticLabel: l10n.planTabsLabel,
          ),
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: [
                _SectionTab(
                  section: PlanSection.upcoming,
                  ownerId: widget.ownerId,
                  emptyTitle: l10n.planUpcomingEmptyTitle,
                  emptyDescription: l10n.planUpcomingEmptyDescription,
                  onFindEvent: widget.onFindEvent,
                ),
                _SectionTab(
                  section: PlanSection.past,
                  ownerId: widget.ownerId,
                  emptyTitle: l10n.planPastEmptyTitle,
                  emptyDescription: l10n.planPastEmptyDescription,
                  onFindEvent: widget.onFindEvent,
                ),
                BlocProvider(
                  create: (context) =>
                      context.di<SavedEventsBloc>()
                        ..add(const SavedEventsEvent.loaded()),
                  child: ScreenReturnListener(
                    onReturn: (context) => context.read<SavedEventsBloc>().add(
                      const SavedEventsEvent.loaded(),
                    ),
                    child: InterfaceLanguageListener(
                      onChanged: (context, _) => context
                          .read<SavedEventsBloc>()
                          .add(const SavedEventsEvent.loaded()),
                      child: SavedEventsList(onFindEvent: widget.onFindEvent),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One list of My events with its own bloc, kept while another tab is
/// shown; it loads again in a new interface language (BRQ-14 AC2).
class _SectionTab extends StatelessWidget {
  const _SectionTab({
    required this.section,
    required this.ownerId,
    required this.emptyTitle,
    required this.emptyDescription,
    required this.onFindEvent,
  });

  final PlanSection section;
  final String ownerId;
  final String emptyTitle;
  final String emptyDescription;
  final VoidCallback onFindEvent;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey('${section.name}-$ownerId'),
      create: (context) => context.di<MyEventsListBloc>(
        param1: section,
        param2: ownerId,
      )..add(const MyEventsListEvent.loaded()),
      // Opened again: statuses and actions may have changed meanwhile.
      child: ScreenReturnListener(
        onReturn: (context) => context.read<MyEventsListBloc>().add(
          const MyEventsListEvent.loaded(),
        ),
        child: InterfaceLanguageListener(
          onChanged: (context, _) => context.read<MyEventsListBloc>().add(
            const MyEventsListEvent.loaded(),
          ),
          child: MyEventsSectionList(
            emptyTitle: emptyTitle,
            emptyDescription: emptyDescription,
            onFindEvent: onFindEvent,
            onCreateEvent: () => unawaited(
              context.router.pushPath(ClientEventsPaths.createEvent()),
            ),
          ),
        ),
      ),
    );
  }
}
