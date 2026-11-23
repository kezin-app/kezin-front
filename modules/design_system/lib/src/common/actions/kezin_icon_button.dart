import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_styles.dart';
import 'package:design_system/src/common/actions/internal/kezin_loading_content.dart';
import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/IconButton`: an icon-only action with a 24 glyph, fixed
/// 48 × 48 by default; [size] small makes the visual box 40 × 40 (padding
/// 8) while the touch target stays 48 × 48.
///
/// [semanticLabel] is the accessible name and must not be empty. The
/// `Outlined` type draws the `Outline` stroke of `Shared/Button/Outlined`.
class KezinIconButton extends StatelessWidget {
  const KezinIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.type = KezinButtonType.primary,
    this.tone = KezinActionTone.normal,
    this.size = KezinButtonSize.medium,
    this.loading = false,
    this.focusNode,
    super.key,
  }) : assert(semanticLabel != '', 'An icon button needs an accessible name');

  /// Figma `Icon`.
  final KezinIcons icon;

  /// Localized accessible name, announced instead of the glyph.
  final String semanticLabel;

  final VoidCallback? onPressed;
  final KezinButtonType type;
  final KezinActionTone tone;

  /// Visual size: small 40, medium 48 (the default), large 64; the glyph
  /// stays 24.
  final KezinButtonSize size;

  /// Figma `Loading`.
  final bool loading;

  /// Lets the owner move focus back to the button (for example after the
  /// menu it opened closes).
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final style = KezinActionStyles.of(
      context.kezinColors,
      type: type,
      tone: tone,
      enabled: enabled,
    );
    final glyph = KezinIcon(icon);

    // Fixed to [size] even where the parent forces a larger size.
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: KezinActionFrame(
        style: style,
        shape: KezinShape.shapeFull,
        enabled: enabled,
        busy: loading,
        onTap: onPressed,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        minSize: Size.square(size.minHeight),
        padding: EdgeInsets.all(size.verticalPadding),
        child: SizedBox.square(
          dimension: KezinSize.icon,
          child: loading
              ? KezinLoadingContent(color: style.content, child: glyph)
              : glyph,
        ),
      ),
    );
  }
}
