import 'package:design_system/src/common/display/kezin_badge.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:flutter/foundation.dart';

/// One tab of `Shared/Tabs` (`Shared/Tabs/Item` or `Tabs/Filled/Item`).
@immutable
class KezinTab {
  const KezinTab({
    required this.label,
    this.icon,
    this.badge,
    this.enabled = true,
  }) : assert(label != '', 'A tab needs a label');

  /// Figma `Label`.
  final String label;

  /// Figma `Icon`; null is `Show Icon=false`.
  final KezinIcons? icon;

  /// Figma `Show Badge`: a dot (Figma) or a count after the label. Its
  /// `semanticLabel` is added to the tab's accessible label.
  final KezinBadge? badge;

  /// Figma `Availability` of the tab.
  final bool enabled;
}
