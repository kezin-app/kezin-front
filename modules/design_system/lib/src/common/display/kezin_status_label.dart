import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/theme/kezin_desktop_theme.dart';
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
/// of the tone never carries the meaning alone, the label does. Under
/// [KezinDesktopTheme] (the Web Admin, Figma `Emphasis=Quiet`) no tone has
/// a stroke.
class KezinStatusLabel extends StatelessWidget {
  const KezinStatusLabel({
    required this.label,
    this.tone = KezinStatusTone.neutral,
    this.icon,
    this.maxLines = 1,
    super.key,
  }) : assert(label != '', 'A status label needs a label');

  /// Figma `Label`.
  final String label;

  final KezinStatusTone tone;

  /// Figma `Show Icon` and the 16 dp glyph.
  final KezinIcons? icon;

  /// Lines before the label ellipsizes; null wraps the whole text, for a
  /// label that can be read nowhere else.
  final int? maxLines;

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
    final outlined = stroke != null && !KezinDesktopTheme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: KezinSize.statusLabelMinHeight,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: background,
          shape: KezinShape.shapeSmall.copyWith(
            side: outlined ? BorderSide(color: stroke) : BorderSide.none,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing8),
          // Loose: the label ellipsizes in a bounded width and takes its
          // natural one in an unbounded row.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                KezinIcon(icon, size: KezinSize.iconSmall, color: glyph),
                const SizedBox(width: KezinSpacing.spacing8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: maxLines,
                  overflow: maxLines == null ? null : TextOverflow.ellipsis,
                  style: context.kezinText.labelLarge?.copyWith(color: content),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
