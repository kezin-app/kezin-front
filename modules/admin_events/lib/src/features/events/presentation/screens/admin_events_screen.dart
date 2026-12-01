import 'package:admin_events/src/features/events/presentation/blocs/events/events_bloc.dart';
import 'package:admin_events/src/features/events/presentation/widgets/events_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The event lookup (BRQ-13 S3 steps 1-2), at `/home/events`: staff find any
/// Public or Private Event by id, title, Organizer, state, review flags or
/// start range.
@RoutePage()
class AdminEventsScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminEventsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => sl<EventsBloc>()..add(const EventsStartedEvent()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => const EventsView();
}
