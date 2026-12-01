import 'package:admin_compliance/src/features/home/presentation/blocs/compliance_home/compliance_home_bloc.dart';
import 'package:admin_compliance/src/features/home/presentation/widgets/compliance_home_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The start of the compliance section (BRQ-13 R6, R7; BRQ-14 4.6), at
/// `/home/compliance`: the logs, the legal documents and the configuration
/// the role may open.
@RoutePage()
class AdminComplianceHomeScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminComplianceHomeScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        sl<ComplianceHomeBloc>()..add(const ComplianceHomeStartedEvent()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => const ComplianceHomeView();
}
