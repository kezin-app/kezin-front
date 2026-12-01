import 'package:admin_events/src/features/events/presentation/blocs/attendance/attendance_bloc.dart';
import 'package:admin_events/src/features/events/presentation/blocs/attendance_correction/attendance_correction_bloc.dart';
import 'package:admin_events/src/features/events/presentation/blocs/event/event_bloc.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The staff card of one event (BRQ-13 S3, A1), at
/// `/home/events/:eventId`. [caseId] is set when it is opened from a case
/// (`?caseId=`).
@RoutePage()
class AdminEventScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminEventScreen({
    @PathParam('eventId') required this.eventId,
    @QueryParam('caseId') this.caseId,
    super.key,
  });

  final String eventId;
  final String? caseId;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => sl<EventBloc>()..add(EventStartedEvent(eventId)),
      ),
      BlocProvider(create: (context) => sl<AttendanceBloc>()),
      BlocProvider(create: (context) => sl<AttendanceCorrectionBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => EventView(caseId: caseId);
}
