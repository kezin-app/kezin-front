import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The snackbar `Close`: `Shared/IconButton` Text with the glyph in
/// `Inverse On Surface`, named by the design-system "Close" string.
class KezinSnackbarCloseButton extends StatelessWidget {
  const KezinSnackbarCloseButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = context.kezinColors.onInverseSurface;
    return KezinActionFrame(
      style: KezinActionStyle(
        content: color,
        stateLayer: color,
        focusRing: color,
      ),
      shape: KezinShape.shapeFull,
      enabled: true,
      onTap: onPressed,
      semanticLabel: context.designL10n.feedbackClose,
      minSize: const Size.square(KezinSize.touchTargetMobile),
      padding: const EdgeInsets.all(KezinSpacing.spacing12),
      child: const KezinIcon(KezinIcons.close),
    );
  }
}
