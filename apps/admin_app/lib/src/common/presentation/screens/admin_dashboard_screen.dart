import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      context.l10n.dashboard,
      style: context.kezinText.headlineMedium,
    ),
  );
}
