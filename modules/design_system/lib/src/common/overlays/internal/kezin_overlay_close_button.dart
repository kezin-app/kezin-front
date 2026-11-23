import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The `Close` of an overlay header: `Shared/IconButton` Text with the
/// `Close` glyph, named by the design-system "Close" string.
class KezinOverlayCloseButton extends StatelessWidget {
  const KezinOverlayCloseButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => KezinIconButton(
    icon: KezinIcons.close,
    semanticLabel: context.designL10n.feedbackClose,
    type: KezinButtonType.text,
    onPressed: onPressed,
  );
}
