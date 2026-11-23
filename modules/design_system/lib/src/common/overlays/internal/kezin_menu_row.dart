import 'package:design_system/src/common/lists/internal/kezin_list_row_frame.dart';
import 'package:design_system/src/common/lists/kezin_list_item.dart';
import 'package:design_system/src/common/overlays/kezin_menu_item.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A row of the Actions and Selection menus: `Shared/ListItem`, with the
/// `Check` on the selected row of a Selection menu. A destructive row
/// draws its icon and label in `Error` on the same 48 dp frame.
class KezinMenuRow extends StatelessWidget {
  const KezinMenuRow({
    required this.item,
    required this.selection,
    required this.onTap,
    super.key,
  });

  final KezinMenuItem item;
  final bool selection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onTap = item.enabled ? this.onTap : null;
    if (!item.destructive) {
      return KezinListItem(
        label: item.label,
        icon: item.icon,
        selectedIcon: item.selectedIcon,
        description: item.description,
        selected: selection && item.selected,
        trailingIcon: selection && item.selected ? KezinIcons.check : null,
        enabled: item.enabled,
        onTap: onTap,
      );
    }

    final scheme = context.kezinColors;
    final description = item.description;
    final icon = item.icon;
    return KezinListRowFrame(
      shape: KezinShape.shapeMedium,
      padding: const EdgeInsets.symmetric(
        horizontal: KezinSpacing.spacing12,
        vertical: KezinSpacing.spacing8,
      ),
      minHeight: KezinSize.listItemCompact,
      stateLayer: scheme.error,
      focusRing: scheme.primary,
      onTap: onTap,
      enabled: item.enabled,
      child: Row(
        spacing: KezinSpacing.spacing12,
        children: [
          if (icon != null) KezinIcon(icon, color: scheme.error),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: KezinSpacing.spacing4,
              children: [
                Text(
                  item.label,
                  style: context.kezinText.labelLarge?.copyWith(
                    color: scheme.error,
                  ),
                ),
                if (description != null)
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.kezinText.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
