import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The head of the case view: the case number as the page heading, its
/// status and, from the server's flags, the legal deadline with the
/// "Overdue" or 80 % marker (BRQ-13 A2, NFR-11). The back and refresh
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
    final tone = formatter.legalTone(deadlines);
    final due = deadlines.legalDueAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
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
                    color: tone == KezinDeadlineTone.overdue
                        ? scheme.error
                        : scheme.onSurface,
                  ),
                ),
              ),
            ),
            ...actions,
          ],
        ),
        Wrap(
          spacing: KezinSpacing.spacing16,
          runSpacing: KezinSpacing.spacing8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            KezinStatusLabel(label: detail.status.label(l10n)),
            KezinDeadlineBadge(
              deadlineLabel: l10n.caseFactLegalDeadline,
              relativeLabel: formatter.relativeOf(due),
              absoluteLabel: formatter.dateTime(due),
              tone: tone,
              markerLabel: switch (tone) {
                KezinDeadlineTone.overdue => l10n.queueDeadlineOverdue,
                KezinDeadlineTone.alerted => l10n.queueDeadlineAlerted,
                KezinDeadlineTone.normal => null,
              },
            ),
          ],
        ),
      ],
    );
  }
}
