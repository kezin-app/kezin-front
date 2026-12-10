import 'package:client_events/src/features/event_page/domain/entities/event_map_point.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_content.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_load_state.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/event_page_where.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// An event page (BRQ-01 AC2, AC14, A20): the event, or its loading,
/// offline, error, rate limit and "Event not found" states. Needs an
/// [EventPageBloc] above it.
class EventPageView extends StatelessWidget {
  const EventPageView({
    required this.onBack,
    this.mapLayerBuilder,
    this.onRoute,
    this.onAttributionTap,
    this.actionBuilder,
    this.membersBuilder,
    super.key,
  });

  /// Leaves the screen.
  final VoidCallback onBack;
  final EventMapLayerBuilder? mapLayerBuilder;
  final ValueChanged<EventMapPoint>? onRoute;
  final VoidCallback? onAttributionTap;

  /// The action area under the content (Epic 104); the screen supplies it.
  final Widget Function(BuildContext context, EventPageDetail event)?
  actionBuilder;

  /// The members section of a member's page (Story 104.7).
  final Widget Function(BuildContext context, EventPageDetail event)?
  membersBuilder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventPageBloc, EventPageState>(
      builder: (context, state) {
        final event = state.event;
        if (event != null) {
          final content = EventPageContent(
            event: event,
            mapLayerBuilder: mapLayerBuilder,
            onRoute: onRoute,
            onAttributionTap: onAttributionTap,
            membersSection: event.isMemberView
                ? membersBuilder?.call(context, event)
                : null,
          );
          final builder = actionBuilder;
          if (builder == null) return content;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: content),
              // At large text the action area can outgrow the screen: it
              // takes at most half of it and scrolls inside that.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height / 2,
                ),
                child: SingleChildScrollView(child: builder(context, event)),
              ),
            ],
          );
        }
        return EventPageLoadState(
          failure: switch (state.status) {
            ErrorStateStatus(:final failure) => failure,
            _ => null,
          },
          retrying: state.retrying,
          onRetry: () =>
              context.read<EventPageBloc>().add(const EventPageEvent.retried()),
          onBack: onBack,
        );
      },
    );
  }
}
