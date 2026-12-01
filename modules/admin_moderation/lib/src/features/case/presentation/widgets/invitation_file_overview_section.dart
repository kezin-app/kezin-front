import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/invitation_file_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The sender of the file and its facts, with a link to the sender's profile
/// (BRQ-13 S9 step 2, R7). The profile is opened with the access reason of
/// a case review; the link shows only when the `admin_users` module has
/// registered its screen.
class InvitationFileOverviewSection extends StatelessWidget {
  const InvitationFileOverviewSection({
    required this.file,
    required this.formatter,
    super.key,
  });

  final InvitationFile file;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final contract = AdminUserProfileRouteContract(
      userId: file.sender.userId,
      caseId: file.reports.firstOrNull?.caseId,
    );
    final decision = file.decision;
    final decidedAt = file.decidedAt;
    return KezinCaseSection(
      title: l10n.inviteFileSectionOverview,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          KezinCaseFacts(
            facts: [
              KezinCaseFact(
                label: l10n.inviteFileFactSender,
                value: file.sender.displayName,
              ),
              KezinCaseFact(
                label: l10n.inviteFileFactOpened,
                value: formatter.dateTime(file.openedAt),
              ),
              KezinCaseFact(
                label: l10n.inviteFileFactReports,
                value: context.formatCount(file.reports.length),
              ),
              KezinCaseFact(
                label: l10n.inviteFileFactNearestDue,
                value: formatter.deadline(
                  file.nearestDueAt,
                  overdue: file.isOverdue,
                ),
                isAlert: file.isOverdue,
              ),
              if (decision != null)
                KezinCaseFact(
                  label: l10n.inviteFileFactDecision,
                  value: decision.label(l10n),
                ),
              if (decidedAt != null)
                KezinCaseFact(
                  label: l10n.inviteFileFactDecidedAt,
                  value: formatter.dateTime(decidedAt),
                ),
            ],
          ),
          if (context.canOpenAdminRoute(contract))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KezinButton(
                label: l10n.inviteFileOpenProfile,
                type: KezinButtonType.outlined,
                size: KezinButtonSize.small,
                expand: false,
                onPressed: () => context.openAdminRoute(contract),
              ),
            ),
        ],
      ),
    );
  }
}
