import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// "Back" to the previous screen of the section (the compliance home).
class ComplianceBackButton extends StatelessWidget {
  const ComplianceBackButton({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: KezinButton(
      label: context.l10n.complianceBack,
      type: KezinButtonType.text,
      size: KezinButtonSize.small,
      expand: false,
      onPressed: () => context.router.maybePop(),
    ),
  );
}
