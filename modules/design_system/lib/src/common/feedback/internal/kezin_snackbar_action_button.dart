import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The snackbar `Action`: `Shared/Button/Text` Small with its label,
/// state layer and focus ring in `Tertiary Container`, readable on
/// `Inverse Surface`.
class KezinSnackbarActionButton extends StatelessWidget {
  const KezinSnackbarActionButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  /// Horizontal padding of the button, for width estimates.
  static const double sidePadding = KezinSpacing.spacing12;

  @override
  Widget build(BuildContext context) {
    final color = context.kezinColors.tertiaryContainer;
    return KezinActionFrame(
      style: KezinActionStyle(
        content: color,
        stateLayer: color,
        focusRing: color,
      ),
      shape: KezinShape.shapeFull,
      enabled: true,
      onTap: onPressed,
      minSize: const Size(KezinSize.buttonMinWidth, KezinSize.buttonSmall),
      padding: const EdgeInsets.symmetric(
        horizontal: sidePadding,
        vertical: KezinSpacing.spacing8,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: context.kezinText.labelLarge?.copyWith(color: color),
      ),
    );
  }
}
