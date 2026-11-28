import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/users/presentation/extensions/admin_user_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The state of a user as a `KezinStatusLabel`: active is Success,
/// blocked Warning, deleted Error and a deletion request Info, each with
/// the Figma icon of its tone.
class UserStatusChip extends StatelessWidget {
  const UserStatusChip({required this.status, super.key});

  final UserStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (status) {
      UserStatus.active => (KezinStatusTone.success, KezinIcons.statusSuccess),
      UserStatus.banned ||
      UserStatus.suspended => (KezinStatusTone.warning, KezinIcons.warning),
      UserStatus.deleted => (KezinStatusTone.error, KezinIcons.error),
      UserStatus.deletionRequested => (KezinStatusTone.info, KezinIcons.info),
    };
    return KezinStatusLabel(
      label: status.localizedName(context.l10n),
      tone: tone,
      icon: icon,
    );
  }
}
