import 'package:design_system/src/common/actions/internal/kezin_action_spinner.dart';
import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/lists/internal/kezin_list_group_scope.dart';
import 'package:design_system/src/common/lists/internal/kezin_list_row_frame.dart';
import 'package:design_system/src/common/lists/internal/kezin_settings_leading_tile.dart';
import 'package:design_system/src/common/lists/internal/kezin_settings_row_content.dart';
import 'package:design_system/src/common/lists/kezin_grouped_row.dart';
import 'package:design_system/src/common/selection/kezin_switch.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The colour role of a leading icon drawn on a tonal tile (the profile
/// menu): the container role of the tile and its on-colour for the icon.
enum KezinSettingsLeadingTone { primary, secondary, tertiary }

/// Figma property `Accessory` of `Shared/ListItem/Settings`.
enum KezinSettingsAccessory {
  /// A navigation row; `Arrow Forward` in `Outline`, mirrored in RTL.
  chevron,

  /// Figma `Switch`: a `KezinSwitch` that toggles alone.
  toggle,

  /// One choice of several; the `Check` glyph marks the selected row.
  check,

  /// No accessory: a value row or an action.
  none,
}

/// `Shared/ListItem/Settings`: the mobile grouped-list row, placed in a
/// `KezinListGroup` (the group clips the corners; the row has none).
///
/// At least 56 high, padding 8 · 16, gap 12; it grows for a description
/// and for the switch. The title wraps; [value] keeps at most half the
/// row and ellipsizes. [tone] destructive draws the leading icon and the
/// title in `Error`.
///
/// Behaviour by [accessory]:
/// * chevron / none: the whole row is the target of [onTap]; without
///   [onTap] the row is static and shows no chevron.
/// * toggle: the switch shows [selected] and calls [onSwitchChanged]; a
///   tap on the switch never also fires [onTap]. Without [onTap] the whole
///   row toggles the switch and is announced as the switch. Without
///   [onSwitchChanged] the switch is drawn disabled.
/// * check: the row shows the `Check` glyph while [selected] and is
///   announced as selected in a mutually exclusive group; a tap calls
///   [onTap].
///
/// [loading] ignores taps and shows the 20 dp spinner in the accessory
/// slot (a toggle row keeps the size of the switch it replaces); [enabled]
/// false draws the row at the disabled opacity and ignores input.
class KezinSettingsRow extends StatelessWidget implements KezinGroupedRow {
  const KezinSettingsRow({
    required this.title,
    this.description,
    this.leadingIcon,
    this.leadingTone,
    this.value,
    this.valueMaxLines = 1,
    this.badge,
    this.accessory = KezinSettingsAccessory.chevron,
    this.tone = KezinActionTone.normal,
    this.selected = false,
    this.onSwitchChanged,
    this.onTap,
    this.enabled = true,
    this.loading = false,
    super.key,
  }) : assert(title != '', 'A settings row needs a title'),
       assert(
         valueMaxLines == null || valueMaxLines > 0,
         'valueMaxLines must be positive',
       );

  /// Figma `Title`.
  final String title;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Figma `Leading Icon`; null is `Show Leading=false`.
  final KezinIcons? leadingIcon;

  /// Draws [leadingIcon] on a rounded tonal tile of this colour role
  /// instead of bare; null keeps the bare icon. Ignored for a destructive
  /// row, whose icon stays `Error`.
  final KezinSettingsLeadingTone? leadingTone;

  /// Figma `Value`; null is `Show Value=false`.
  final String? value;

  /// Lines the value may take before an ellipsis; Figma's one line by
  /// default, null to wrap without limit (for an id or an e-mail that must
  /// stay readable). The value keeps at most half of the width it shares
  /// with the title either way.
  final int? valueMaxLines;

  /// Figma `Badge`; null is `Show Badge=false`.
  final KezinBadge? badge;

  final KezinSettingsAccessory accessory;

  /// Figma `Tone`: Default or Destructive.
  final KezinActionTone tone;

  /// Check: the selected row. Toggle: the switch is On.
  final bool selected;

  final ValueChanged<bool>? onSwitchChanged;
  final VoidCallback? onTap;

  /// Figma `Availability`.
  final bool enabled;

  final bool loading;

  @override
  bool get hasLeading => leadingIcon != null;

  KezinSettingsLeadingTile? _tile(ColorScheme scheme) => switch (leadingTone) {
    KezinSettingsLeadingTone.primary => KezinSettingsLeadingTile(
      fill: scheme.primaryContainer,
      icon: scheme.onPrimaryContainer,
    ),
    KezinSettingsLeadingTone.secondary => KezinSettingsLeadingTile(
      fill: scheme.secondaryContainer,
      icon: scheme.onSecondaryContainer,
    ),
    KezinSettingsLeadingTone.tertiary => KezinSettingsLeadingTile(
      fill: scheme.tertiaryContainer,
      icon: scheme.onTertiaryContainer,
    ),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final destructive = tone == KezinActionTone.destructive;
    final onSwitchChanged = this.onSwitchChanged;
    final toggle = accessory == KezinSettingsAccessory.toggle;
    // A switch row without its own action toggles from anywhere.
    final rowToggles = toggle && onTap == null && onSwitchChanged != null;

    final Widget? accessoryWidget;
    if (loading) {
      final spinner = KezinActionSpinner(color: scheme.primary);
      // The spinner takes the place of the switch and keeps its size, so
      // the row and its wrapped description do not change while it saves.
      accessoryWidget = toggle
          ? SizedBox(
              width: KezinSize.switchTarget,
              height: KezinSize.touchTargetMobile,
              child: Center(child: spinner),
            )
          : spinner;
    } else {
      accessoryWidget = switch (accessory) {
        // A chevron promises navigation; a row without an action has none.
        KezinSettingsAccessory.chevron =>
          onTap == null ? null : const _Chevron(),
        KezinSettingsAccessory.check =>
          selected
              ? KezinIcon(KezinIcons.check, color: scheme.primary)
              : const SizedBox.square(dimension: KezinSize.icon),
        KezinSettingsAccessory.toggle => _Switch(
          selected: selected,
          enabled: enabled,
          label: title,
          onChanged: onSwitchChanged,
          partOfRow: rowToggles || !enabled,
        ),
        KezinSettingsAccessory.none => null,
      };
    }

    final VoidCallback? onRowTap;
    if (rowToggles) {
      onRowTap = () => onSwitchChanged(!selected);
    } else {
      onRowTap = onTap;
    }

    return KezinListRowFrame(
      // No corners of its own; the first and last rows of a group take the
      // group corners, so the focus ring is not cut by the group clip.
      shape: RoundedRectangleBorder(
        borderRadius: KezinListGroupScope.radiusOf(context),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing16,
        vertical: KezinSpacing.spacing8,
      ),
      minHeight: KezinSize.listItem56,
      stateLayer: destructive ? scheme.error : scheme.onSurface,
      focusRing: scheme.primary,
      onTap: onRowTap,
      enabled: enabled,
      busy: loading,
      selected: accessory == KezinSettingsAccessory.check ? selected : null,
      inMutuallyExclusiveGroup: accessory == KezinSettingsAccessory.check,
      toggled: rowToggles || (toggle && !enabled) ? selected : null,
      child: KezinSettingsRowContent(
        title: title,
        titleColor: destructive ? scheme.error : scheme.onSurface,
        leadingIcon: leadingIcon,
        leadingColor: destructive ? scheme.error : scheme.primary,
        leadingTile: destructive ? null : _tile(scheme),
        description: description,
        value: value,
        valueMaxLines: valueMaxLines,
        badge: badge,
        accessory: accessoryWidget,
      ),
    );
  }
}

/// Figma `Chevron`: `Arrow Forward` 20 in `Outline`, pointing to the end.
class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Transform.flip(
    flipX: Directionality.of(context) == TextDirection.rtl,
    child: KezinIcon(
      KezinIcons.arrowForward,
      size: KezinSize.settingsChevron,
      color: context.kezinColors.outline,
    ),
  );
}

/// The `Shared/Switch` accessory. When the row itself toggles (or is
/// disabled), the switch is drawn but the row is the one focus stop and
/// semantics node; a disabled row also ignores taps on the switch. The
/// row draws the disabled opacity, so the switch keeps its enabled paint.
class _Switch extends StatelessWidget {
  const _Switch({
    required this.selected,
    required this.enabled,
    required this.label,
    required this.onChanged,
    required this.partOfRow,
  });

  final bool selected;
  final bool enabled;
  final String label;
  final ValueChanged<bool>? onChanged;
  final bool partOfRow;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final Widget control = KezinSwitch(
      selected: selected,
      onChanged: onChanged ?? (_) {},
      availability: onChanged == null
          ? KezinFieldAvailability.disabled
          : KezinFieldAvailability.enabled,
      semanticLabel: label,
    );
    if (!partOfRow) return control;
    return IgnorePointer(
      ignoring: !enabled,
      child: ExcludeFocus(child: ExcludeSemantics(child: control)),
    );
  }
}
