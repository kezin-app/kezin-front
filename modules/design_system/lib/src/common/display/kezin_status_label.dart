import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Tone` of `Shared/StatusLabel`. The icons Figma shows by
/// default are noted per tone.
enum KezinStatusTone {
  /// `Surface Container High`; icon `Info`.
  neutral,

  /// `Secondary Container` with a `Brand` stroke; icon `Info`.
  info,

  /// `Surface Container Highest` with a `Primary` stroke; icon
  /// `Status/Success`.
  success,

  /// `Tertiary Container`; icon `Warning`.
  warning,

  /// `Error Container`; icon `Error`.
  error,
}

/// `Shared/StatusLabel`: a static status, for example a user's state or a
/// role. Interactive values are chips instead.
///
/// Hugs its content (at least 32 high, padding 8, gap 8, Corner/Small);
/// in a bounded width the label ellipsizes on one line. Screen readers
/// read the label as text. [icon] null is `Show Icon=false`; the colour
/// of the tone never carries the meaning alone, the label does.
class KezinStatusLabel extends StatelessWidget {
  const KezinStatusLabel({
    required this.label,
    this.tone = KezinStatusTone.neutral,
    this.icon,
    super.key,
  }) : assert(label != '', 'A status label needs a label');

  /// Figma `Label`.
  final String label;

  final KezinStatusTone tone;

  /// Figma `Show Icon` and the 16 dp glyph.
  final KezinIcons? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final brand = context.kezinBrand;
    final (
      Color background,
      Color? stroke,
      Color content,
      Color glyph,
    ) = switch (tone) {
      KezinStatusTone.neutral => (
        scheme.surfaceContainerHigh,
        null,
        scheme.onSurface,
        scheme.onSurfaceVariant,
      ),
      KezinStatusTone.info => (
        scheme.secondaryContainer,
        brand.brand,
        scheme.onSecondaryContainer,
        brand.brand,
      ),
      KezinStatusTone.success => (
        scheme.surfaceContainerHighest,
        scheme.primary,
        scheme.onSurface,
        scheme.primary,
      ),
      KezinStatusTone.warning => (
        scheme.tertiaryContainer,
        null,
        scheme.onTertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      KezinStatusTone.error => (
        scheme.errorContainer,
        null,
        scheme.onErrorContainer,
        scheme.onErrorContainer,
      ),
    };
    final icon = this.icon;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: KezinSize.statusLabelMinHeight,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: background,
          shape: KezinShape.shapeSmall.copyWith(
            side: stroke == null ? BorderSide.none : BorderSide(color: stroke),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing8),
          // The label flexes (and ellipsizes) only in a bounded width; in an
          // unbounded one it takes its natural width.
          child: LayoutBuilder(
            builder: (context, constraints) {
              final text = Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.kezinText.labelLarge?.copyWith(color: content),
              );
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    KezinIcon(icon, size: KezinSize.iconSmall, color: glyph),
                    const SizedBox(width: KezinSpacing.spacing8),
                  ],
                  if (constraints.hasBoundedWidth)
                    Flexible(child: text)
                  else
                    text,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
