import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// "Page not found" inside the shell, for an address under `/home` that
/// matches no section.
@RoutePage()
class AdminNotFoundScreen extends StatelessWidget {
  const AdminNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminPageTitle(
      title: l10n.pageNotFoundTitle,
      child: Center(
        child: KezinStateView(
          illustration: StatusIllustration.empty,
          title: l10n.pageNotFoundTitle,
          description: l10n.pageNotFoundDescription,
        ),
      ),
    );
  }
}
