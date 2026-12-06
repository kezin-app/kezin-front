import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';

/// One row of the signed-in `Product/Shared/AccountMenu`
/// (`Shared/ListItem/Settings` with a chevron), for example «Мой профиль»
/// or «Уведомления» with its unread [count].
@immutable
class KezinAccountMenuItem {
  const KezinAccountMenuItem({
    required this.label,
    this.icon,
    this.count,
    this.onTap,
  }) : assert(label != '', 'A menu row needs a label');

  final String label;

  /// Optional leading glyph.
  final KezinIcons? icon;

  /// Unread count shown as a badge; null or 0 hides it.
  final int? count;

  /// Opens the section; null shows a static row without a chevron.
  final VoidCallback? onTap;
}
