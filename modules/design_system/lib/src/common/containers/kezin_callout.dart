import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/containers/internal/kezin_surface.dart';
import 'package:design_system/src/common/containers/kezin_container.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Size` of `Shared/Callout`.
enum KezinCalloutSize {
  /// Mobile and narrow columns: padding 16, gap 12, title `headline/small`,
  /// actions stacked at full width.
  compact,

  /// Wide desktop: padding 32, gap 16, title `display/small`, actions in a
  /// row that hug their labels.
  large,
}

/// Figma property `Appearance` of `Shared/Callout`.
enum KezinCalloutAppearance {
  /// `Surface Container`.
  filled,

  /// `Surface` with a 1 dp `Outline Variant` stroke.
  outlined,
}

/// `Shared/Callout`: the meaningful block of a screen (hero, promo, the
/// next plan, the participation block) with an optional overline, a
/// title, an optional description and up to two actions, on a Corner/Large
/// surface.
///
/// Fills the width its parent gives (240 where it is unbounded) and hugs
/// its height; texts wrap.
/// [overline], [description] and the action labels null are the Figma
/// `Show …=false` properties; an action whose callback is null is drawn
/// disabled. The title is announced as a heading.
class KezinCallout extends StatelessWidget {
  const KezinCallout({
    required this.title,
    this.size = KezinCalloutSize.compact,
    this.appearance = KezinCalloutAppearance.filled,
    this.overline,
    this.description,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    super.key,
  }) : assert(title != '', 'A callout needs a title');

  /// Figma `Title`.
  final String title;
  final KezinCalloutSize size;
  final KezinCalloutAppearance appearance;

  /// Figma `Overline`, `label/large` `On Surface Variant`.
  final String? overline;

  /// Figma `Description`, `body/large` `On Surface Variant`.
  final String? description;

  /// Figma `Primary Action` (`Shared/Button/Primary`, Medium).
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;

  /// Figma `Secondary Action` (`Shared/Button/Outlined`, Medium).
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final compact = size == KezinCalloutSize.compact;
    final overline = this.overline;
    final description = this.description;
    final primaryLabel = primaryActionLabel;
    final secondaryLabel = secondaryActionLabel;
    final actions = [
      if (primaryLabel != null)
        KezinButton(
          label: primaryLabel,
          onPressed: onPrimaryAction,
          expand: compact,
        ),
      if (secondaryLabel != null)
        KezinButton(
          label: secondaryLabel,
          onPressed: onSecondaryAction,
          type: KezinButtonType.outlined,
          expand: compact,
        ),
    ];

    return KezinFiniteWidth(
      fallback: KezinSize.containerMinWidth,
      child: KezinSurface(
        appearance: appearance == KezinCalloutAppearance.filled
            ? KezinContainerAppearance.filled
            : KezinContainerAppearance.outlined,
        background: appearance == KezinCalloutAppearance.filled
            ? scheme.surfaceContainer
            : null,
        child: Padding(
          padding: EdgeInsets.all(
            compact ? KezinSpacing.spacing16 : KezinSpacing.spacing32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: compact ? KezinSpacing.spacing12 : KezinSpacing.spacing16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: KezinSpacing.spacing8,
                children: [
                  if (overline != null)
                    Text(
                      overline,
                      style: text.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: (compact ? text.headlineSmall : text.displaySmall)
                          ?.copyWith(color: scheme.onSurface),
                    ),
                  ),
                  if (description != null)
                    Text(
                      description,
                      style: text.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              if (actions.isNotEmpty && compact)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: KezinSpacing.spacing8,
                  children: actions,
                ),
              if (actions.isNotEmpty && !compact)
                Wrap(
                  spacing: KezinSpacing.spacing8,
                  runSpacing: KezinSpacing.spacing8,
                  children: actions,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
