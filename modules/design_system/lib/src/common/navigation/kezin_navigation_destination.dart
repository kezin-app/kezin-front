import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:flutter/foundation.dart';

/// One destination of a navigation shell (`Desktop/NavigationRail`,
/// `Product/Mobile/BottomNavigation`, `Product/Desktop/Sidebar`): the data
/// of one `Shared/NavigationItem`.
///
/// A shell shows only the destinations it is given, so a caller hides a
/// section by leaving it out.
@immutable
class KezinNavigationDestination {
  const KezinNavigationDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badge,
    this.enabled = true,
  }) : assert(label != '', 'A navigation destination needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Outline Icon`, shown while not selected.
  final KezinIcons icon;

  /// Figma `Filled Icon`, shown while selected.
  final KezinIcons selectedIcon;

  /// Figma `Show Badge`: a dot or a count; its `semanticLabel` joins the
  /// item's accessible label.
  final KezinBadge? badge;

  /// Figma `Availability`.
  final bool enabled;
}
