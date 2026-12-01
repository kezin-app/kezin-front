import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/invitation_file_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The sender's invitation history: invitations sent, reports in the last 30
/// days and every earlier cooldown, automatic ones marked (BRQ-13 S9 step 2,
/// A25). The counts come from the invitations module through the server.
class InvitationFileHistorySection extends StatelessWidget {
  const InvitationFileHistorySection({
    required this.history,
    required this.formatter,
    super.key,
  });

  final SenderHistory history;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinCaseSection(
      title: l10n.inviteFileSectionHistory,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          KezinCaseFacts(
            facts: [
              KezinCaseFact(
                label: l10n.inviteFileFactSentTotal,
                value: context.formatCount(history.sentTotal),
              ),
              KezinCaseFact(
                label: l10n.inviteFileFactSentMonth,
                value: context.formatCount(history.sentLast30Days),
              ),
              KezinCaseFact(
                label: l10n.inviteFileFactReportedMonth,
                value: context.formatCount(history.reportedLast30Days),
              ),
            ],
          ),
          KezinCaseTimeline(
            label: l10n.inviteFileCooldownsLabel,
            emptyLabel: l10n.inviteFileCooldownsEmpty,
            entries: [
              for (final cooldown in history.cooldowns)
                KezinCaseTimelineEntry(
                  statusLabel: cooldown.line(l10n),
                  timeLabel: formatter.dateTime(cooldown.appliedAt),
                  detailLabel: l10n.inviteFileCooldownPeriod(
                    formatter.dateTime(cooldown.appliedAt),
                    formatter.dateTime(cooldown.until),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
