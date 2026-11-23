import 'package:design_system/src/common/actions/internal/kezin_action_style.dart';
import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:material_ui/material_ui.dart';

/// Colors of `Shared/Button/*` and `Shared/IconButton` per type, tone and
/// availability, from the variable bindings of the Figma variants.
abstract final class KezinActionStyles {
  static KezinActionStyle of(
    ColorScheme scheme, {
    required KezinButtonType type,
    required KezinActionTone tone,
    required bool enabled,
  }) {
    final destructive = tone == KezinActionTone.destructive;
    final accent = destructive ? scheme.error : scheme.primary;
    final outline = type == KezinButtonType.outlined;

    if (!enabled) {
      return KezinActionStyle.disabled(
        scheme,
        filled:
            type == KezinButtonType.primary ||
            type == KezinButtonType.secondary,
        focusRing: type == KezinButtonType.primary
            ? (destructive ? scheme.onError : scheme.onPrimary)
            : accent,
        border: outline
            ? BorderSide(
                color: scheme.outlineVariant,
                // The token decides the width, not Flutter's default.
                // ignore: avoid_redundant_argument_values
                width: KezinSize.strokeDefault,
              )
            : null,
      );
    }

    return switch (type) {
      KezinButtonType.primary => KezinActionStyle(
        background: accent,
        content: destructive ? scheme.onError : scheme.onPrimary,
        stateLayer: destructive ? scheme.onError : scheme.onPrimary,
        focusRing: destructive ? scheme.onError : scheme.onPrimary,
      ),
      KezinButtonType.secondary => KezinActionStyle(
        background: destructive
            ? scheme.errorContainer
            : scheme.secondaryContainer,
        content: destructive
            ? scheme.onErrorContainer
            : scheme.onSecondaryContainer,
        stateLayer: destructive
            ? scheme.onErrorContainer
            : scheme.onSecondaryContainer,
        focusRing: accent,
      ),
      KezinButtonType.outlined => KezinActionStyle(
        border: BorderSide(
          color: scheme.outline,
          // The token decides the width, not Flutter's default.
          // ignore: avoid_redundant_argument_values
          width: KezinSize.strokeDefault,
        ),
        content: accent,
        stateLayer: accent,
        focusRing: accent,
      ),
      KezinButtonType.text => KezinActionStyle(
        content: accent,
        stateLayer: accent,
        focusRing: accent,
      ),
    };
  }
}
