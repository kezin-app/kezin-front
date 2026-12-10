import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/actions/kezin_link_text.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Shared/Link`: the body style of the text the
/// link sits in.
enum KezinLinkSize {
  /// In `body/medium` text.
  medium,

  /// In `body/large` text.
  large,
}

/// `Shared/Link`: a text link in `Primary`, underlined while hovered or
/// pressed.
///
/// Hugs its label with 2 · 4 padding and wraps by words when the label is
/// wider than the space (Figma `Layout & Resizing`); a word longer than a
/// line breaks by characters. The touch target follows the platform minimum
/// around the link without changing its layout size. [onPressed] null is
/// `Availability=Disabled`. A link inside a paragraph is a
/// [KezinLinkText].
class KezinLink extends StatefulWidget {
  const KezinLink({
    required this.label,
    required this.onPressed,
    this.size = KezinLinkSize.medium,
    this.showExternalIcon = false,
    super.key,
  }) : assert(label != '', 'A link needs a label');

  /// Figma `Label`: names the destination, never "click here".
  final String label;
  final VoidCallback? onPressed;
  final KezinLinkSize size;

  /// Figma `Show External Icon`: an `Open In New` glyph after the label.
  final bool showExternalIcon;

  @override
  State<KezinLink> createState() => _KezinLinkState();
}

class _KezinLinkState extends State<KezinLink> {
  final _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final enabled = widget.onPressed != null;
    final content = enabled
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: KezinState.disabledContent);
    final text = switch (widget.size) {
      KezinLinkSize.medium => context.kezinText.bodyMedium,
      KezinLinkSize.large => context.kezinText.bodyLarge,
    };

    return KezinActionFrame(
      style: KezinActionStyle(
        content: content,
        stateLayer: scheme.primary,
        focusRing: scheme.primary,
      ),
      shape: KezinShape.shapeExtraSmall,
      enabled: enabled,
      isLink: true,
      onTap: widget.onPressed,
      statesController: _states,
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing4,
        vertical: KezinSpacing.spacing2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ValueListenableBuilder(
              valueListenable: _states,
              builder: (context, states, _) => Text(
                widget.label,
                style: text?.copyWith(
                  decoration:
                      states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  color: content,
                  decorationColor: content,
                ),
              ),
            ),
          ),
          if (widget.showExternalIcon)
            const KezinIcon(KezinIcons.openInNew, size: KezinSize.iconSmall),
        ],
      ),
    );
  }
}
