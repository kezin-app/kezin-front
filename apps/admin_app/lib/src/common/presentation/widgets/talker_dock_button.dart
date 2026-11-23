import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class TalkerDockButton extends StatelessWidget {
  const TalkerDockButton({required this.openTalker, super.key});

  final VoidCallback openTalker;

  @override
  Widget build(BuildContext context) => KezinButton(
    label: context.l10n.devTalkerOpen,
    onPressed: openTalker,
    size: KezinButtonSize.small,
    expand: false,
  );
}
