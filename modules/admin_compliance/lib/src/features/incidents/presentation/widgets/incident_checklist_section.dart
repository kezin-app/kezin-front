import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The checklist of an incident: contain, assess, notify the authorized body,
/// notify affected users, remediate, document (BRQ-13 S5 step 2). Each line
/// shows when the step was done or offers to record it; "notify the
/// authorized body" also opens the prefilled notice and "notify users" opens
/// the notice dialog, which records its step by sending. A closed incident
/// offers nothing (R6). The server judges the order of the steps.
class IncidentChecklistSection extends StatelessWidget {
  const IncidentChecklistSection({
    required this.incident,
    required this.onRecord,
    required this.onAuthorityNotice,
    required this.onNotifyUsers,
    super.key,
  });

  final Incident incident;
  final ValueChanged<IncidentStepKind> onRecord;
  final VoidCallback onAuthorityNotice;
  final VoidCallback onNotifyUsers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ComplianceFormatter(l10n);
    final closed = incident.summary.status == IncidentStatus.closed;
    return KezinCaseSection(
      title: l10n.incidentChecklistTitle,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.incidentChecklistTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing8,
          children: [
            for (final item in incident.checklist)
              _ChecklistLine(
                item: item,
                doneText: switch (item.doneAt) {
                  final doneAt? when item.done => l10n.incidentChecklistDoneAt(
                    format.dateTime(doneAt),
                  ),
                  _ => null,
                },
                closed: closed,
                onRecord: onRecord,
                onAuthorityNotice: onAuthorityNotice,
                onNotifyUsers: onNotifyUsers,
              ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistLine extends StatelessWidget {
  const _ChecklistLine({
    required this.item,
    required this.doneText,
    required this.closed,
    required this.onRecord,
    required this.onAuthorityNotice,
    required this.onNotifyUsers,
  });

  final IncidentChecklistItem item;
  final String? doneText;
  final bool closed;
  final ValueChanged<IncidentStepKind> onRecord;
  final VoidCallback onAuthorityNotice;
  final VoidCallback onNotifyUsers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = item.kind.label(l10n);
    final canAct = !closed && !item.done;
    // Three columns, so the states line up whatever buttons a step has.
    return Row(
      spacing: KezinSpacing.spacing16,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.kezinText.titleSmall),
              if (doneText case final text?)
                Text(
                  text,
                  style: context.kezinText.bodySmall?.copyWith(
                    color: context.kezinColors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: KezinStatusLabel(
              label: item.done
                  ? l10n.incidentChecklistDone
                  : l10n.incidentChecklistNotDone,
              tone: item.done
                  ? KezinStatusTone.success
                  : KezinStatusTone.neutral,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: KezinSpacing.spacing8,
            runSpacing: KezinSpacing.spacing8,
            children: [
              if (item.kind == IncidentStepKind.notifyAuthority && !closed)
                KezinButton(
                  label: l10n.incidentAuthorityNoticeButton,
                  type: KezinButtonType.outlined,
                  size: KezinButtonSize.small,
                  expand: false,
                  onPressed: onAuthorityNotice,
                ),
              if (canAct && item.kind == IncidentStepKind.notifyUsers)
                KezinButton(
                  label: l10n.incidentNotifyButton,
                  type: KezinButtonType.outlined,
                  size: KezinButtonSize.small,
                  expand: false,
                  onPressed: onNotifyUsers,
                )
              else if (canAct)
                KezinButton(
                  label: l10n.incidentStepRecord,
                  type: KezinButtonType.outlined,
                  size: KezinButtonSize.small,
                  expand: false,
                  semanticLabel: l10n.incidentStepRecordSemantics(label),
                  onPressed: () => onRecord(item.kind),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
