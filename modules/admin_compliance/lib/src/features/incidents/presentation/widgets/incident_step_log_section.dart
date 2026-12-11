import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The step log of an incident, oldest first (BRQ-13 S5 step 3, R6): every
/// entry with its time, who recorded it, the evidence and the note. Entries
/// are never edited or deleted; "Add note" appends a remark or a correction
/// and is the only action. A closed incident offers none.
class IncidentStepLogSection extends StatelessWidget {
  const IncidentStepLogSection({
    required this.incident,
    required this.onAddNote,
    super.key,
  });

  final Incident incident;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ComplianceFormatter(l10n);
    final closed = incident.summary.status == IncidentStatus.closed;
    return KezinCaseSection(
      title: l10n.incidentLogTitle,
      trailing: closed
          ? null
          : KezinButton(
              label: l10n.incidentLogAddNote,
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              expand: false,
              onPressed: onAddNote,
            ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.incidentLogTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing12,
          children: [
            Text(
              closed
                  ? l10n.incidentLogDescriptionClosed
                  : l10n.incidentLogDescription,
              style: context.kezinText.bodySmall?.copyWith(
                color: context.kezinColors.onSurfaceVariant,
              ),
            ),
            if (incident.steps.isEmpty)
              Text(l10n.incidentLogEmpty, style: context.kezinText.bodyMedium),
            for (final step in incident.steps)
              _StepEntry(
                title: l10n.incidentLogEntry(
                  step.kind.label(l10n),
                  format.dateTime(step.doneAt),
                  step.recordedBy.displayName,
                ),
                lines: [
                  if (step.classification case final value?)
                    l10n.incidentLogClassification(value.label(l10n)),
                  if (step.evidenceRef case final reference?)
                    l10n.incidentLogEvidence(reference),
                  ?step.note,
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StepEntry extends StatelessWidget {
  const _StepEntry({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: context.kezinText.titleSmall),
      for (final line in lines)
        SelectionArea(
          child: Text(line, style: context.kezinText.bodyMedium),
        ),
    ],
  );
}
