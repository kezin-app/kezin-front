import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/my_events_list/my_events_list_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/widgets/my_events_section_list.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The content of the My events tab for a signed-in user (BRQ-08 S1). The
/// client app places it in the tab and passes [onFindEvent], which switches to
/// the feed.
class MyEventsView extends StatelessWidget {
  const MyEventsView({
    required this.ownerId,
    required this.onFindEvent,
    super.key,
  });

  /// The signed-in user (for the Draft on this device).
  final String ownerId;
  final VoidCallback onFindEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      key: ValueKey('upcoming-$ownerId'),
      create: (context) => context.di<MyEventsListBloc>(
        param1: PlanSection.upcoming,
        param2: ownerId,
      )..add(const MyEventsListEvent.loaded()),
      child: MyEventsSectionList(
        emptyTitle: l10n.planUpcomingEmptyTitle,
        emptyDescription: l10n.planUpcomingEmptyDescription,
        onFindEvent: onFindEvent,
        onCreateEvent: () =>
            context.openClientRoute(const CreateEventRouteContract()),
      ),
    );
  }
}
