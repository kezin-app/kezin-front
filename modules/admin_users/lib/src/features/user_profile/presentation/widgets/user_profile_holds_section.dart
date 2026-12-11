import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The legal holds of the account (BRQ-13 S3 step 2, A11). With [onPlace]
/// and [onRelease] (Super admin, Admin and moderators) a hold can be placed
/// and an active one released, each with a reason; without them the section
/// is read-only. Released holds stay listed: nothing is edited or deleted
/// (R6).
class UserProfileHoldsSection extends StatelessWidget {
  const UserProfileHoldsSection({
    required this.holds,
    this.onPlace,
    this.onRelease,
    super.key,
  });

  final List<UserLegalHold> holds;
  final VoidCallback? onPlace;
  final ValueChanged<UserLegalHold>? onRelease;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AdminUsersFormatter(l10n);
    final onRelease = this.onRelease;
    return KezinCaseSection(
      title: l10n.profileSectionHolds,
      trailing: onPlace == null
          ? null
          : KezinButton(
              label: l10n.profileHoldPlace,
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              expand: false,
              onPressed: onPlace,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing8,
        children: [
          if (holds.isEmpty)
            Text(l10n.profileNoHolds, style: context.kezinText.bodyMedium),
          for (final hold in holds)
            Row(
              spacing: KezinSpacing.spacing16,
              children: [
                Expanded(
                  child: Text(
                    [
                      l10n.profileHoldLine(
                        hold.reason,
                        format.dateTime(hold.placedAt),
                        hold.placedBy,
                      ),
                      if (hold.releasedAt case final released?)
                        l10n.profileHoldReleased(
                          format.dateTime(released),
                        )
                      else
                        l10n.profileHoldActive,
                    ].join(' · '),
                    style: context.kezinText.bodyMedium,
                  ),
                ),
                if (onRelease != null && hold.isActive)
                  KezinButton(
                    label: l10n.profileHoldRelease,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    semanticLabel: l10n.profileHoldReleaseSemantics(
                      hold.reason,
                    ),
                    onPressed: () => onRelease(hold),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
