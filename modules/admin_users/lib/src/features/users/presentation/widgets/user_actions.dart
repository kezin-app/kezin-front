import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class UserActions extends StatelessWidget {
  const UserActions({
    required this.user,
    required this.loading,
    required this.onApproveDeletionRequest,
    required this.onBlockUser,
    required this.onUnblockUser,
    super.key,
  });

  final User user;
  final bool loading;
  final VoidCallback onApproveDeletionRequest;
  final VoidCallback onBlockUser;
  final VoidCallback onUnblockUser;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canApproveDeletion = user.status == UserStatus.deletionRequested;
    final canBlock =
        user.status != UserStatus.banned &&
        user.status != UserStatus.suspended &&
        user.status != UserStatus.deleted;
    final canUnblock =
        user.status == UserStatus.banned || user.status == UserStatus.suspended;

    if (!canApproveDeletion && !canBlock && !canUnblock) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: KezinSpacing.spacing12,
      runSpacing: KezinSpacing.spacing12,
      children: [
        if (canApproveDeletion)
          KezinButton(
            type: KezinButtonType.outlined,
            tone: KezinActionTone.destructive,
            onPressed: onApproveDeletionRequest,
            loading: loading,
            label: l10n.userActionApproveDeletionRequest,
            leadingIcon: KezinIcons.trash,
          ),
        if (canBlock)
          KezinButton(
            type: KezinButtonType.outlined,
            tone: KezinActionTone.destructive,
            onPressed: onBlockUser,
            loading: loading,
            label: l10n.userActionBlock,
          ),
        if (canUnblock)
          KezinButton(
            type: KezinButtonType.outlined,
            onPressed: onUnblockUser,
            loading: loading,
            label: l10n.userActionUnblock,
          ),
      ],
    );
  }
}
