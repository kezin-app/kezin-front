import 'package:design_system/src/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/actions/internal/kezin_action_styles.dart';
import 'package:design_system/src/actions/internal/kezin_loading_content.dart';
import 'package:design_system/src/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/icons/kezin_icon.dart';
import 'package:design_system/src/icons/kezin_icons.dart';
import 'package:design_system/src/tokens/kezin_shape.dart';
import 'package:design_system/src/tokens/kezin_size.dart';
import 'package:design_system/src/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type`: the four component sets `Shared/Button/Primary`,
/// `/Secondary`, `/Outlined` and `/Text`; also `Shared/IconButton`.
enum KezinButtonType { primary, secondary, outlined, text }

/// Figma property `Size` of `Shared/Button/*`: visual height 40 / 48 / 64.
enum KezinButtonSize {
  /// Inside cards, list rows, toolbars and filters. The touch target stays
  /// 48 dp.
  small(KezinSize.buttonSmall, KezinSpacing.spacing8, KezinSpacing.spacing24),

  /// The main action of a screen; the default.
  medium(
    KezinSize.buttonMedium,
    KezinSpacing.spacing12,
    KezinSpacing.spacing24,
  ),

  /// Showcase only.
  large(KezinSize.buttonLarge, KezinSpacing.spacing20, KezinSpacing.spacing32);

  const KezinButtonSize(this.minHeight, this.verticalPadding, this.sidePadding);

  final double minHeight;
  final double verticalPadding;
  final double sidePadding;
}

/// Figma property `Tone` of `Shared/Button/*` and `Shared/IconButton`.
enum KezinActionTone {
  normal,

  /// Error roles, for actions that delete or block.
  destructive,
}

/// `Shared/Button/Primary`, `/Secondary`, `/Outlined` and `/Text` of page
/// `01 — Base · Shared`.
///
/// Hugs its content (at least 64 wide) and takes the width its parent
/// forces, for example inside a stretched `Column` or an `Expanded`; the
/// content stays centred and the label takes the space between the icons.
/// Heights are minimums: with large text the button grows instead of
/// clipping, and the label stays on one line with an ellipsis.
///
/// [onPressed] null is Figma `Availability=Disabled`. While [loading] the
/// spinner covers the hidden label, so the size does not change, and taps
/// are ignored.
class KezinButton extends StatelessWidget {
  const KezinButton({
    required this.label,
    required this.onPressed,
    this.type = KezinButtonType.primary,
    this.size = KezinButtonSize.medium,
    this.tone = KezinActionTone.normal,
    this.loading = false,
    this.leadingIcon,
    this.trailingIcon,
    super.key,
  }) : assert(label != '', 'A button needs a label');

  /// Figma `Label`.
  final String label;
  final VoidCallback? onPressed;
  final KezinButtonType type;
  final KezinButtonSize size;
  final KezinActionTone tone;

  /// Figma `Loading`.
  final bool loading;

  /// Figma `Leading Icon`; null is `Show Leading Icon` off.
  final KezinIcons? leadingIcon;

  /// Figma `Trailing Icon`; null is `Show Trailing Icon` off.
  final KezinIcons? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final style = KezinActionStyles.of(
      context.kezinColors,
      type: type,
      tone: tone,
      enabled: enabled,
    );
    final leadingIcon = this.leadingIcon;
    final trailingIcon = this.trailingIcon;

    final content = IntrinsicWidth(
      child: Row(
        spacing: KezinSpacing.spacing8,
        children: [
          if (leadingIcon != null) KezinIcon(leadingIcon),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.kezinText.labelLarge?.copyWith(
                color: style.content,
              ),
            ),
          ),
          if (trailingIcon != null) KezinIcon(trailingIcon),
        ],
      ),
    );

    return KezinActionFrame(
      style: style,
      shape: KezinShape.shapeFull,
      enabled: enabled,
      busy: loading,
      onTap: onPressed,
      minSize: Size(KezinSize.buttonMinWidth, size.minHeight),
      padding: EdgeInsets.symmetric(
        horizontal: size.sidePadding,
        vertical: size.verticalPadding,
      ),
      child: loading
          ? KezinLoadingContent(color: style.content, child: content)
          : content,
    );
  }
}
