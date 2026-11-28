import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/common/lists/internal/kezin_settings_leading_tile.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The auto-layout row of `Shared/ListItem/Settings` and
/// `Shared/ListAction`: `Leading`, `Copy`, `Value`, `Badge` and the
/// accessory, 12 apart, centred vertically.
///
/// The copy takes the remaining width and its title wraps (or ellipsizes
/// after [titleMaxLines]); the value keeps at most half of the width it
/// shares with the copy and ellipsizes on one line.
class KezinSettingsRowContent extends StatelessWidget {
  const KezinSettingsRowContent({
    required this.title,
    required this.titleColor,
    required this.leadingColor,
    this.leadingIcon,
    this.leadingTile,
    this.titleMaxLines,
    this.description,
    this.value,
    this.valueMaxLines = 1,
    this.badge,
    this.accessory,
    super.key,
  });

  final String title;
  final Color titleColor;
  final Color leadingColor;
  final KezinIcons? leadingIcon;

  /// Draws the leading icon on a rounded tonal tile; null draws it bare.
  final KezinSettingsLeadingTile? leadingTile;
  final int? titleMaxLines;
  final String? description;
  final String? value;
  final int? valueMaxLines;
  final KezinBadge? badge;
  final Widget? accessory;

  @override
  Widget build(BuildContext context) {
    final leadingIcon = this.leadingIcon;
    final value = this.value;
    final badge = this.badge;
    final accessory = this.accessory;
    const gap = SizedBox(width: KezinSpacing.spacing12);
    final copy = _Copy(content: this);

    return Row(
      children: [
        if (leadingIcon != null) ...[
          if (leadingTile case final tile?)
            DecoratedBox(
              decoration: ShapeDecoration(
                color: tile.fill,
                // Full corners, like the buttons.
                shape: KezinShape.shapeFull,
              ),
              child: SizedBox.square(
                dimension: KezinSize.settingsLeadingTile,
                child: Center(
                  child: KezinIcon(
                    leadingIcon,
                    size: KezinSize.settingsLeadingIcon,
                    color: tile.icon,
                  ),
                ),
              ),
            )
          else
            SizedBox.square(
              dimension: KezinSize.settingsLeading,
              child: Center(
                child: KezinIcon(
                  leadingIcon,
                  size: KezinSize.settingsLeadingIcon,
                  color: leadingColor,
                ),
              ),
            ),
          gap,
        ],
        Expanded(
          child: value == null
              ? copy
              // The value keeps at most half of the space it shares with
              // the copy.
              : LayoutBuilder(
                  builder: (context, constraints) => Row(
                    children: [
                      Expanded(child: copy),
                      gap,
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth / 2,
                        ),
                        child: _Value(value: value, maxLines: valueMaxLines),
                      ),
                    ],
                  ),
                ),
        ),
        if (badge != null && badge.isVisible) ...[gap, badge],
        if (accessory != null) ...[gap, accessory],
      ],
    );
  }
}

/// Figma `Copy`: `Title` (wrapping) and the optional `Description`, 2
/// apart.
class _Copy extends StatelessWidget {
  const _Copy({required this.content});

  final KezinSettingsRowContent content;

  @override
  Widget build(BuildContext context) {
    final text = context.kezinText;
    final description = content.description;
    final titleMaxLines = content.titleMaxLines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          content.title,
          maxLines: titleMaxLines,
          overflow: titleMaxLines == null ? null : TextOverflow.ellipsis,
          style: text.bodyLarge?.copyWith(color: content.titleColor),
        ),
        if (description != null) ...[
          const SizedBox(height: KezinSpacing.spacing2),
          Text(
            description,
            style: text.bodySmall?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Figma `Value`: `body/large` in `On Surface Variant`, one line unless
/// the row allows more.
class _Value extends StatelessWidget {
  const _Value({required this.value, required this.maxLines});

  final String value;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    value,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: context.kezinText.bodyLarge?.copyWith(
      color: context.kezinColors.onSurfaceVariant,
    ),
  );
}
