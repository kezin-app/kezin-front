import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/containers/kezin_divider.dart';
import 'package:design_system/src/common/lists/kezin_settings_row.dart';
import 'package:design_system/src/common/overlays/internal/kezin_menu_row.dart';
import 'package:design_system/src/common/overlays/internal/kezin_overlay_route.dart';
import 'package:design_system/src/common/overlays/kezin_menu_item.dart';
import 'package:design_system/src/common/overlays/kezin_popover.dart';
import 'package:design_system/src/common/overlays/kezin_popover_placement.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/mobile/overlays/kezin_bottom_sheet.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/Menu`.
enum KezinMenuType {
  /// Commands: `Shared/ListItem` rows (48 dp), padding 8, gap 4.
  actions,

  /// One choice: like [actions], the selected row in `Primary` with a
  /// check.
  selection,

  /// The mobile list of a `Mobile/BottomSheet` slot: `Shared/ListItem/
  /// Settings` rows (56 dp, leading icon), no padding; in a selection
  /// the selected row shows the check.
  sheet,
}

/// `Shared/Menu`: a list of actions or of choices. It has no surface of
/// its own — [KezinMenu.show] places it in a `Shared/Popover` from 840 dp
/// window width and in a `Mobile/BottomSheet` below it.
///
/// Actions and Selection are 256–480 wide and hug the longest row; Sheet
/// fills the width. Arrow keys move between rows. Destructive rows are in
/// `Error`; no confirmation is added.
class KezinMenu extends StatelessWidget {
  const KezinMenu({
    required this.items,
    this.type = KezinMenuType.actions,
    this.selection = false,
    this.title,
    super.key,
  }) : assert(items.length > 0, 'A menu needs items'),
       assert(
         !selection || type == KezinMenuType.sheet,
         'selection applies to the Sheet type; use KezinMenuType.selection',
       );

  final List<KezinMenuItem> items;
  final KezinMenuType type;

  /// In the Sheet type: rows are choices and the selected one is checked
  /// (the Actions / Selection types carry this in [type]).
  final bool selection;

  /// Figma `Title`; null is `Show Title=false`.
  final String? title;

  /// Opens a menu of [items] beside the widget of [anchorContext] (window
  /// width from 840 dp: a popover with an Actions or, with [selection], a
  /// Selection menu) or in a bottom sheet (narrower: a Sheet menu under
  /// [title]; [useRootNavigator] lifts it above a nested navigator).
  /// [alignEnd] lines the popover's end edge up with the anchor's instead of
  /// centring it. Choosing a row closes the menu, then runs the row's callback.
  /// Completes when the menu is closed.
  static Future<void> show(
    BuildContext anchorContext, {
    required List<KezinMenuItem> items,
    String? title,
    bool selection = false,
    KezinPopoverPlacement placement = KezinPopoverPlacement.bottom,
    bool alignEnd = false,
    bool useRootNavigator = false,
  }) async {
    final wide =
        MediaQuery.sizeOf(anchorContext).width >= KezinSize.breakpointExpanded;
    VoidCallback? chosen;
    List<KezinMenuItem> closing(BuildContext context) => [
      for (final item in items)
        KezinMenuItem(
          label: item.label,
          icon: item.icon,
          selectedIcon: item.selectedIcon,
          description: item.description,
          selected: item.selected,
          enabled: item.enabled,
          destructive: item.destructive,
          separated: item.separated,
          onSelected: () {
            chosen = item.onSelected;
            KezinOverlayRoute.close<void>(context);
          },
        ),
    ];

    if (wide) {
      await KezinPopover.show<void>(
        anchorContext,
        placement: placement,
        alignEnd: alignEnd,
        showArrow: false,
        padded: false,
        builder: (context) => KezinMenu(
          items: closing(context),
          title: title,
          type: selection ? KezinMenuType.selection : KezinMenuType.actions,
        ),
      );
    } else {
      await KezinBottomSheet.show<void>(
        anchorContext,
        useRootNavigator: useRootNavigator,
        builder: (context) => KezinBottomSheet<void>(
          title: title,
          child: KezinMenu(
            items: closing(context),
            type: KezinMenuType.sheet,
            selection: selection,
          ),
        ),
      );
    }
    chosen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final sheet = type == KezinMenuType.sheet;
    final rows = <Widget>[
      if (title != null)
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sheet ? KezinSpacing.spacing16 : KezinSpacing.spacing0,
          ),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.kezinText.titleSmall?.copyWith(
                color: context.kezinColors.onSurface,
              ),
            ),
          ),
        ),
      for (final item in items) ...[
        if (item.separated) const KezinDivider(),
        if (sheet)
          KezinSettingsRow(
            title: item.label,
            description: item.description,
            leadingIcon: item.icon,
            accessory: selection
                ? KezinSettingsAccessory.check
                : KezinSettingsAccessory.none,
            selected: selection && item.selected,
            tone: item.destructive
                ? KezinActionTone.destructive
                : KezinActionTone.normal,
            enabled: item.enabled,
            onTap: item.onSelected,
          )
        else
          KezinMenuRow(
            item: item,
            selection: type == KezinMenuType.selection,
            onTap: item.onSelected,
          ),
      ],
    ];

    final list = Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      },
      child: FocusTraversalGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: sheet ? KezinSpacing.spacing0 : KezinSpacing.spacing4,
          children: rows,
        ),
      ),
    );
    if (sheet) return list;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: KezinSize.menuMinWidth,
        maxWidth: KezinSize.menuMaxWidth,
      ),
      child: IntrinsicWidth(
        child: Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing8),
          child: list,
        ),
      ),
    );
  }
}
