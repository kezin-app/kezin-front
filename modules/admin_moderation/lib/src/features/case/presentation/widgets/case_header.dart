import 'dart:async';

import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_deadlines_row.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The head of the case view: the case number as the page heading, its
/// status and the deadlines the server sent, the legal one with the
/// "Overdue" or 80 % marker (BRQ-13 A2, R1, NFR-11). The actions are
/// the caller's.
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
    final deadlines = detail.deadlines;
    final targetDue = deadlines.targetDueAt;
    // The triage deadline is met once the case is triaged.
    final triageDue =
        detail.needsTriage && detail.status == ReportCaseStatus.received
        ? deadlines.triageDueAt
        : null;
    // An appeal names its two deadlines as the target and the maximum time
    // of the decision (BRQ-13 A10).
    final decisionTimes = detail.isAppeal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinAdminPageHeader(
          title: l10n.caseTitle(detail.caseNumber),
          labels: [KezinStatusLabel(label: detail.status.label(l10n))],
          onBack: () => unawaited(context.router.maybePop()),
          actions: actions,
        ),
        // A case that is over counts nothing down; its overview names the
        // legal deadline it had.
        if (!detail.isFinished)
          CaseDeadlinesRow(
            deadlines: [
              CaseNamedDeadline(
                label: decisionTimes
                    ? l10n.caseAppealFactMaximum
                    : l10n.caseFactLegalDeadline,
                deadline: formatter.legalDeadline(deadlines),
              ),
              if (targetDue != null)
                CaseNamedDeadline(
                  label: decisionTimes
                      ? l10n.caseAppealFactTarget
                      : l10n.caseFactTargetDeadline,
                  deadline: formatter.deadlineOf(targetDue),
                ),
              if (triageDue != null)
                CaseNamedDeadline(
                  label: l10n.caseFactTriageDeadline,
                  deadline: formatter.deadlineOf(triageDue),
                ),
            ],
          ),
      ],
    );
  }
}
