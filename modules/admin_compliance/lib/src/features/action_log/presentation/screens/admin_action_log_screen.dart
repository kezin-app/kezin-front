import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log/action_log_bloc.dart';
import 'package:admin_compliance/src/features/action_log/presentation/widgets/action_log_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The staff action log (BRQ-13 R6, A17, AC6, AC13; Q-AUDITS-1), at
/// `/home/compliance/action-log`: every action of staff and of the system,
/// newest first, read-only.
@RoutePage()
class AdminActionLogScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminActionLogScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        sl<ActionLogBloc>()..add(const ActionLogStartedEvent()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => const ActionLogView();
}
