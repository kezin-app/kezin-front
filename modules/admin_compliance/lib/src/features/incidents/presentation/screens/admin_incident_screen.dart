import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident/incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// One security incident (BRQ-13 S5, A14), at
/// `/home/compliance/incidents/:incidentId`.
@RoutePage()
class AdminIncidentScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminIncidentScreen({
    @PathParam('incidentId') required this.incidentId,
    super.key,
  });

  final String incidentId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        sl<IncidentBloc>()..add(IncidentStartedEvent(incidentId)),
    child: this,
  );

  @override
  Widget build(BuildContext context) => const IncidentView();
}
