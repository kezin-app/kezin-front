import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The empty home of the shell: no feature section is a landing page, the
/// sidebar holds the sections the role can use (BRQ-13 R11).
@RoutePage()
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: KezinStateView(
      illustration: StatusIllustration.empty,
      title: context.l10n.homeEmptyTitle,
      description: context.l10n.homeEmptyDescription,
    ),
  );
}
