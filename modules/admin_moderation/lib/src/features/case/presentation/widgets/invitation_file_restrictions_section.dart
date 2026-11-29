import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The sender's earlier restrictions from the action log as immutable
/// records: no edit or delete (BRQ-13 S9 step 2, R6).
class InvitationFileRestrictionsSection extends StatelessWidget {
  const InvitationFileRestrictionsSection({
    required this.actions,
    required this.formatter,
    super.key,
  });

  final List<CaseAction> actions;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinCaseSection(
      title: l10n.inviteFileSectionRestrictions,
      child: KezinCaseTimeline(
        label: l10n.inviteFileRestrictionsLabel,
        emptyLabel: l10n.inviteFileRestrictionsEmpty,
        entries: [
          for (final action in actions)
            KezinCaseTimelineEntry(
              statusLabel: l10n.caseActionLine(
                action.type.label(l10n),
                action.status.label(l10n),
              ),
              timeLabel: formatter.dateTime(action.createdAt),
              actorLabel: action.actor?.displayName ?? l10n.caseTimelineSystem,
              detailLabel: switch ((action.ruleCode, action.reason)) {
                (final rule?, final reason?) => l10n.caseActionDetail(
                  rule,
                  reason,
                ),
                (final rule?, null) => rule,
                (null, final reason) => reason,
              },
            ),
        ],
      ),
    );
  }
}
