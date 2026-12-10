import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/widgets/user_status_chip.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The head of a profile: the name, the status, and the Refresh, Back and
/// "Apply action" buttons. [onApplyAction] is null when the role has no
/// action or the profile is opened from a case.
class UserProfileHeader extends StatelessWidget {
  const UserProfileHeader({
    required this.profile,
    required this.loading,
    required this.refreshing,
    required this.onRefresh,
    required this.onBack,
    this.onApplyAction,
    this.onOpenDataRequests,
    super.key,
  });

  final UserProfile profile;
  final bool loading;
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onBack;
  final VoidCallback? onApplyAction;

  /// Null unless the profile was opened with the data-subject-request
  /// reason and the role may see the requests.
  final VoidCallback? onOpenDataRequests;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: KezinSpacing.spacing12,
      runSpacing: KezinSpacing.spacing12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          header: true,
          child: Text(
            profile.displayName ?? l10n.usersErasedName,
            style: context.kezinTextEmphasized.headlineMedium,
          ),
        ),
        UserStatusChip(status: profile.status),
        KezinButton(
          label: l10n.profileRefresh,
          type: KezinButtonType.text,
          size: KezinButtonSize.small,
          expand: false,
          loading: loading && refreshing,
          onPressed: loading && !refreshing ? null : onRefresh,
        ),
        KezinButton(
          label: l10n.profileBack,
          type: KezinButtonType.outlined,
          size: KezinButtonSize.small,
          expand: false,
          onPressed: onBack,
        ),
        if (onOpenDataRequests != null)
          KezinButton(
            label: l10n.profileDataRequests,
            type: KezinButtonType.outlined,
            size: KezinButtonSize.small,
            expand: false,
            onPressed: onOpenDataRequests,
          ),
        if (onApplyAction != null)
          KezinButton(
            label: l10n.profileApplyAction,
            size: KezinButtonSize.small,
            expand: false,
            semanticLabel: l10n.profileApplyActionSemantics,
            onPressed: onApplyAction,
          ),
      ],
    );
  }
}
