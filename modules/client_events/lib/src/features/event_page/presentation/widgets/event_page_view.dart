import 'package:client_events/src/features/event_page/domain/entities/event_map_point.dart';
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
    this.mapLayerBuilder = openStreetMapLayer,
    this.onRoute,
    this.onAttributionTap,
    super.key,
  });

  /// Leaves the screen.
  final VoidCallback onBack;
  final EventMapLayerBuilder mapLayerBuilder;
  final ValueChanged<EventMapPoint>? onRoute;
  final VoidCallback? onAttributionTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventPageBloc, EventPageState>(
      builder: (context, state) {
        final event = state.event;
        if (event != null) {
          return EventPageContent(
            event: event,
            mapLayerBuilder: mapLayerBuilder,
            onRoute: onRoute,
            onAttributionTap: onAttributionTap,
          );
        }
        return EventPageLoadState(
          failure: switch (state.status) {
            ErrorStateStatus(:final failure) => failure,
            _ => null,
          },
          onRetry: () =>
              context.read<EventPageBloc>().add(const EventPageEvent.retried()),
          onBack: onBack,
        );
      },
    );
  }
}
