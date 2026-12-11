import 'package:admin_users/src/common/presentation/extensions/admin_user_status_labels_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/common/presentation/widgets/user_status_chip.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// Status, phone, sign-in methods and dates (BRQ-13 S3 step 2). The phone is
/// the full number only when the server sent it (the `full` view); otherwise
/// it is masked (R7, AC8).
class UserProfileDetailsSection extends StatelessWidget {
  const UserProfileDetailsSection({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = AdminUsersFormatter(l10n);
    final phone = profile.phone;
    final last4 = profile.phoneLast4;
    final until = profile.statusUntil;
    final reason = profile.statusReason;
    final due = profile.deletionDueOn;
    return KezinCaseSection(
      title: l10n.profileSectionDetails,
      trailing: UserStatusChip(status: profile.status),
      child: KezinCaseFacts(
        facts: [
          KezinCaseFact(
            label: l10n.profileFactStatus,
            value: profile.status.label(l10n),
          ),
          if (until != null)
            KezinCaseFact(
              label: l10n.profileFactStatusUntil,
              value: format.dateTime(until),
            ),
          if (reason != null && reason.isNotEmpty)
            KezinCaseFact(label: l10n.profileFactStatusReason, value: reason),
          KezinCaseFact(
            label: l10n.profileFactPhone,
            value:
                phone ??
                (last4 == null
                    ? l10n.usersNoPhone
                    : l10n.usersPhoneMasked(last4)),
          ),
          KezinCaseFact(
            label: l10n.profileFactPhoneState,
            value: profile.phoneVerified
                ? l10n.profilePhoneConfirmed
                : l10n.profilePhoneNotConfirmed,
          ),
          KezinCaseFact(
            label: l10n.profileFactSignIn,
            value: profile.signInMethods.isEmpty
                ? '-'
                : profile.signInMethods.map((m) => m.label(l10n)).join(', '),
          ),
          KezinCaseFact(
            label: l10n.profileFactRegistered,
            value: format.dateTime(profile.createdAt),
          ),
          KezinCaseFact(
            label: l10n.profileFactCommercial,
            value: profile.isCommercial ? l10n.profileYes : l10n.profileNo,
          ),
          if (due != null)
            KezinCaseFact(
              label: l10n.profileFactDeletionDue,
              value: format.dateText(due),
            ),
        ],
      ),
    );
  }
}
