import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// Reputation and reliability; staff see the reliability percent, which
/// other users never see (BRQ-13 S3 step 2; BRQ-02 R1).
class UserProfileStatsSection extends StatelessWidget {
  const UserProfileStatsSection({required this.stats, super.key});

  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final attendance = stats.attendanceRatePercent;
    final reliability = stats.reliabilityPercent;
    return KezinCaseSection(
      title: l10n.profileSectionStats,
      child: KezinCaseFacts(
        minColumnWidth: 200,
        facts: [
          KezinCaseFact(
            label: l10n.profileStatCreated,
            value: context.formatCount(stats.eventsCreated),
          ),
          KezinCaseFact(
            label: l10n.profileStatHeld,
            value: context.formatCount(stats.eventsHeld),
          ),
          KezinCaseFact(
            label: l10n.profileStatAttended,
            value: context.formatCount(stats.eventsAttended),
          ),
          KezinCaseFact(
            label: l10n.profileStatCancellations,
            value: context.formatCount(stats.cancellations90d),
          ),
          KezinCaseFact(
            label: l10n.profileStatAttendance,
            value: attendance == null
                ? l10n.profileStatNoData
                : l10n.profileStatPercent(attendance),
          ),
          KezinCaseFact(
            label: l10n.profileStatReliability,
            value: reliability == null
                ? l10n.profileStatNoData
                : stats.reliabilityRestricted
                ? l10n.profileStatReliabilityRestricted(reliability)
                : l10n.profileStatPercent(reliability),
            isAlert: stats.reliabilityRestricted,
          ),
        ],
      ),
    );
  }
}
