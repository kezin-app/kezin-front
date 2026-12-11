import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_state_row.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The head of the case view: the case number as the page heading, its
/// status and the deadlines the server sent, the legal one with the
/// "Overdue" or 80 % marker (BRQ-13 A2, R1, NFR-11). The back and refresh
/// buttons are the caller's.
class CaseHeader extends StatelessWidget {
  const CaseHeader({
    required this.detail,
    required this.formatter,
    required this.actions,
    super.key,
  });

  final CaseDetail detail;
  final CaseFormatter formatter;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final deadlines = detail.deadlines;
    final targetDue = deadlines.targetDueAt;
    final triageDue = deadlines.triageDueAt;
    // An appeal names its two deadlines as the target and the maximum time
    // of the decision (BRQ-13 A10).
    final decisionTimes = detail.isAppeal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        Row(
          spacing: KezinSpacing.spacing8,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.caseTitle(detail.caseNumber),
                  style: context.kezinText.headlineSmall?.copyWith(
                    color: deadlines.isOverdue
                        ? scheme.error
                        : scheme.onSurface,
                  ),
                ),
              ),
            ),
            ...actions,
          ],
        ),
        CaseStateRow(
          statusLabel: detail.status.label(l10n),
          deadlines: [
            CaseStateDeadline(
              label: decisionTimes
                  ? l10n.caseAppealFactMaximum
                  : l10n.caseFactLegalDeadline,
              deadline: formatter.legalDeadline(deadlines),
            ),
            if (targetDue != null)
              CaseStateDeadline(
                label: decisionTimes
                    ? l10n.caseAppealFactTarget
                    : l10n.caseFactTargetDeadline,
                deadline: formatter.deadlineOf(targetDue),
              ),
            if (triageDue != null)
              CaseStateDeadline(
                label: l10n.caseFactTriageDeadline,
                deadline: formatter.deadlineOf(triageDue),
              ),
          ],
        ),
      ],
    );
  }
}
