import 'package:admin_compliance/src/features/access_log/presentation/blocs/access_log/access_log_bloc.dart';
import 'package:admin_compliance/src/features/access_log/presentation/widgets/access_log_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The access log (BRQ-13 R7), at `/home/compliance/access-log`: every
/// full-profile view, case view, export and deletion with actor, time,
/// object and reason. For super admin and admin only.
@RoutePage()
class AdminAccessLogScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminAccessLogScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        sl<AccessLogBloc>()..add(const AccessLogStartedEvent()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => const AccessLogView();
}
