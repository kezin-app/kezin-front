import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_list/incident_list_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_list_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The security incidents (BRQ-13 S5, R10, A14; AC11), at
/// `/home/compliance/incidents`: every incident with its authority deadline,
/// for super admin and admin.
@RoutePage()
class AdminIncidentsScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminIncidentsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        sl<IncidentListBloc>()..add(const IncidentListStartedEvent()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => const IncidentListView();
}
