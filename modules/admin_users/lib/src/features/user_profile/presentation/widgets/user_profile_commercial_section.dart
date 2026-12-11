import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The Commercial badge of the account (BRQ-02 S7, A11). The line says who
/// set it; a badge set by a moderator cannot be turned off by the user, and a
/// warning goes through a case. With [onChange] (Super admin, Admin and
/// moderators) the badge is set or cleared with a reason; without it the
/// section is read-only.
class UserProfileCommercialSection extends StatelessWidget {
  const UserProfileCommercialSection({
    required this.profile,
    this.onChange,
    super.key,
  });

  final UserProfile profile;

  /// Called with the badge state that the button asks for.
  final ValueChanged<bool>? onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onChange = this.onChange;
    final state = !profile.isCommercial
        ? l10n.profileCommercialNotSet
        : profile.commercialSetBy == UserCommercialSetBy.moderator
        ? l10n.profileCommercialSetByModerator
        : l10n.profileCommercialSetByUser;
    return KezinCaseSection(
      title: l10n.profileSectionCommercial,
      trailing: onChange == null
          ? null
          : KezinButton(
              label: profile.isCommercial
                  ? l10n.profileCommercialClear
                  : l10n.profileCommercialSet,
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              expand: false,
              onPressed: () => onChange(!profile.isCommercial),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing8,
        children: [
          Text(state, style: context.kezinText.bodyMedium),
          Text(
            l10n.profileCommercialHelp,
            style: context.kezinText.bodySmall?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
