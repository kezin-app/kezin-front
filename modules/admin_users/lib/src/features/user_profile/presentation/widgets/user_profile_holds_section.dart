import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The legal holds of the account, read-only (BRQ-13 S3 step 2).
class UserProfileHoldsSection extends StatelessWidget {
  const UserProfileHoldsSection({required this.holds, super.key});

  final List<UserLegalHold> holds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = DateFormat.yMd(l10n.localeName).add_Hm();
    return KezinCaseSection(
      title: l10n.profileSectionHolds,
      child: holds.isEmpty
          ? Text(l10n.profileNoHolds, style: context.kezinText.bodyMedium)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing8,
              children: [
                for (final hold in holds)
                  Text(
                    [
                      l10n.profileHoldLine(
                        hold.reason,
                        format.format(hold.placedAt.toLocal()),
                        hold.placedBy,
                      ),
                      if (hold.releasedAt case final released?)
                        l10n.profileHoldReleased(
                          format.format(released.toLocal()),
                        )
                      else
                        l10n.profileHoldActive,
                    ].join(' · '),
                    style: context.kezinText.bodyMedium,
                  ),
              ],
            ),
    );
  }
}
