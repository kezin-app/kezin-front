import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alert_read/staff_alert_read_bloc.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alerts/staff_alerts_bloc.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/widgets/staff_alerts_view.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/presentation/widgets/staff_web_push_notice.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The staff alerts (BRQ-13 A2, A13, A14, A17), at `/home/moderation/alerts`:
/// deadline alerts at 80 %, the emergency admin notice, the user-count early
/// warning and incident countdowns, newest first.
@RoutePage()
class AdminStaffAlertsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminStaffAlertsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<StaffAlertsBloc>()..add(const StaffAlertsStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<StaffAlertReadBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      StaffWebPushNotice(),
      Expanded(child: StaffAlertsView()),
    ],
  );
}
