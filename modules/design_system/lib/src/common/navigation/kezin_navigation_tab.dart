import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/common/navigation/internal/kezin_tab_item.dart';
import 'package:design_system/src/common/navigation/kezin_tab.dart';
import 'package:design_system/src/common/navigation/kezin_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Tabs/Item` (Primary) used as a link of a main navigation, for
/// example the sections of `Product/Desktop/Header` (BRQ-12 S5).
///
/// Looks like a Primary tab of a Scrollable `KezinTabs`: hugs its label,
/// 48 high, padding 12 · 16, `label/large`; the [selected] item is in
/// `Primary` with the 2 dp bottom indicator, the others in `On Surface
/// Variant`; a [badge] follows the label. Unlike `KezinTabs` it is not a
/// tab bar: screen readers get a link with the selected state (Flutter
/// web's engine maps `selected` outside tabs to `aria-current`; not
/// verified in a browser), every item is its own Tab stop and a tap
/// on the selected item still calls [onPressed]. [onPressed] null is
/// `Availability=Disabled`.
class KezinNavigationTab extends StatelessWidget {
  const KezinNavigationTab({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.badge,
    super.key,
  }) : assert(label != '', 'A navigation tab needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Selection`: the current section.
  final bool selected;

  final VoidCallback? onPressed;

  /// Figma `Show Badge`: a dot or a count after the label. Its
  /// `semanticLabel` joins the item's accessible label.
  final KezinBadge? badge;

  @override
  Widget build(BuildContext context) {
    final onPressed = this.onPressed;
    return KezinTabItem(
      tab: KezinTab(label: label, badge: badge),
      appearance: KezinTabsAppearance.primary,
      selected: selected,
      enabled: onPressed != null,
      hug: true,
      focusNode: null,
      navigation: true,
      onTap: onPressed ?? _ignore,
    );
  }

  static void _ignore() {}
}
