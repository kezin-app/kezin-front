import 'package:design_system/src/desktop/internal/kezin_interaction_frame.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `.Desktop/Internal/PageNumber`: a 40 × 40 Corner/Medium page button,
/// `label/large`. Unselected `Surface` / `On Surface`, Hovered `Surface
/// Container High`, Pressed `Surface Container Highest`; Selected
/// `Surface Container Highest` in the emphasized style (a filled block
/// would compete with the page's main action); Focused a 2 dp `Primary`
/// ring; Disabled 38 %. Named "Page N" and marked selected for screen readers.
class KezinPageNumber extends StatelessWidget {
  const KezinPageNumber({
    required this.page,
    required this.selected,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  /// 1-based page number shown.
  final int page;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final ring = context.kezinElevations.focusIndicator.copyWith(
      color: scheme.primary,
    );
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      enabled: enabled,
      label: context.designL10n.paginationPage(page),
      child: ExcludeSemantics(
        child: KezinInteractionFrame(
          enabled: enabled,
          onTap: selected ? null : onTap,
          builder: (context, states) {
            final fill = selected
                ? scheme.surfaceContainerHighest
                : states.contains(WidgetState.pressed)
                ? scheme.surfaceContainerHighest
                : states.contains(WidgetState.hovered)
                ? scheme.surfaceContainerHigh
                : scheme.surface;
            final box = Container(
              constraints: const BoxConstraints(
                minWidth: KezinSize.buttonSmall,
                minHeight: KezinSize.buttonSmall,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: KezinShape.radiusMedium,
              ),
              foregroundDecoration: states.contains(WidgetState.focused)
                  ? BoxDecoration(
                      border: Border.fromBorderSide(ring),
                      borderRadius: KezinShape.radiusMedium,
                    )
                  : null,
              child: Text(
                '$page',
                maxLines: 1,
                style:
                    (selected
                            ? context.kezinTextEmphasized.labelLarge
                            : context.kezinText.labelLarge)
                        ?.copyWith(color: scheme.onSurface),
              ),
            );
            return enabled
                ? box
                : Opacity(opacity: KezinState.disabledContent, child: box);
          },
        ),
      ),
    );
  }
}
