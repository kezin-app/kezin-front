import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/overlays/kezin_menu.dart';
import 'package:design_system/src/common/overlays/kezin_menu_item.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Rows per page` of `Desktop/Pagination`: the [label] (`body/medium` `On
/// Surface Variant`) and, gap 8, `.Desktop/Internal/PageSize` — a
/// `Shared/Button/Outlined` Small with the [pageSize] and a chevron that
/// opens a `Shared/Menu` Selection of the [pageSizes]. Label and button
/// are read together.
class KezinPageSizeControl extends StatelessWidget {
  const KezinPageSizeControl({
    required this.label,
    required this.pageSize,
    required this.pageSizes,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  final String label;
  final int pageSize;
  final List<int> pageSizes;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final color = context.kezinColors.onSurfaceVariant;
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: KezinSpacing.spacing8,
        children: [
          Flexible(
            child: Text(
              label,
              style: context.kezinText.bodyMedium?.copyWith(
                color: enabled
                    ? color
                    : color.withValues(alpha: KezinState.disabledContent),
              ),
            ),
          ),
          Builder(
            builder: (anchor) => KezinButton(
              label: '$pageSize',
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              trailingIcon: KezinIcons.expandMore,
              onPressed: enabled && pageSizes.isNotEmpty
                  ? () => KezinMenu.show(
                      anchor,
                      selection: true,
                      items: [
                        for (final size in pageSizes)
                          KezinMenuItem(
                            label: '$size',
                            selected: size == pageSize,
                            onSelected: () {
                              if (size != pageSize) onChanged(size);
                            },
                          ),
                      ],
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
