import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:admin_app/src/desktop_gate/admin_desktop_gate.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The full-screen "Use a desktop browser" state of [AdminDesktopGate].
class AdminDesktopGatePage extends StatelessWidget {
  const AdminDesktopGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminPageTitle(
      title: l10n.desktopGateTitle,
      child: Scaffold(
        body: Semantics(
          container: true,
          label: l10n.desktopGateSemanticsLabel,
          child: KezinAnswerPage(
            status: KezinAnswerPageStatus.empty,
            illustration: StatusIllustration.info,
            title: l10n.desktopGateTitle,
            description: l10n.desktopGateDescription(
              AdminDesktopGate.minWidth.toInt(),
            ),
          ),
        ),
      ),
    );
  }
}
