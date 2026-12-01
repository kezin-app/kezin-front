import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The end of an incident (BRQ-13 S5 step 4, A14, R6). An open incident
/// offers "Close incident"; a closed one shows when and by whom it was closed,
/// the root cause, the fix and the justification, and no edit, reopen or
/// delete control.
class IncidentClosingSection extends StatelessWidget {
  const IncidentClosingSection({
    required this.incident,
    required this.onClose,
    super.key,
  });

  final Incident incident;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!incident.isClosed) {
      return KezinCaseSection(
        title: l10n.incidentCloseSection,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing12,
          children: [
            Text(
              l10n.incidentCloseSectionHint,
              style: context.kezinText.bodyMedium,
            ),
            KezinButton(
              label: l10n.incidentCloseButton,
              type: KezinButtonType.outlined,
              expand: false,
              onPressed: onClose,
            ),
          ],
        ),
      );
    }
    final format = ComplianceFormatter(l10n);
    final closedAt = incident.summary.closedAt;
    final closedBy = incident.closedBy;
    final dash = l10n.complianceNone;
    return KezinCaseSection(
      title: l10n.incidentClosedSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          if (closedAt != null && closedBy != null)
            KezinBanner(
              title: l10n.incidentClosedTitle,
              message: l10n.incidentClosedMessage(
                format.dateTime(closedAt),
                closedBy.displayName,
              ),
            ),
          KezinCaseFacts(
            facts: [
              KezinCaseFact(
                label: l10n.incidentFactRootCause,
                value: incident.rootCause ?? dash,
              ),
              KezinCaseFact(
                label: l10n.incidentFactFix,
                value: incident.fix ?? dash,
              ),
              if (incident.notBreachJustification case final reason?)
                KezinCaseFact(
                  label: l10n.incidentFactJustification,
                  value: reason,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
