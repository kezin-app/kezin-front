import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the user is verified: `Check` in `Primary` or `Close` in `On
/// Surface Variant`; the tooltip «Да» / «Нет» also names it for screen
/// readers (announced once: the glyph has no label of its own).
class UserVerifiedIcon extends StatelessWidget {
  const UserVerifiedIcon({required this.verified, super.key});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.kezinColors;
    final label = verified ? l10n.usersYes : l10n.usersNo;

    return KezinTooltip(
      message: label,
      child: KezinIcon(
        verified ? KezinIcons.check : KezinIcons.close,
        color: verified ? colors.primary : colors.onSurfaceVariant,
      ),
    );
  }
}
