import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The notices sent to users from the incident (BRQ-13 S5 step 3, AC11):
/// when, to whom, how many and through which channels. Read-only.
class IncidentNoticesSection extends StatelessWidget {
  const IncidentNoticesSection({required this.incident, super.key});

  final Incident incident;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ComplianceFormatter(l10n);
    return KezinCaseSection(
      title: l10n.incidentNoticesTitle,
      child: incident.userNotices.isEmpty
          ? Text(l10n.incidentNoticesEmpty, style: context.kezinText.bodyMedium)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing8,
              children: [
                for (final notice in incident.userNotices)
                  Text(
                    l10n.incidentNoticeLine(
                      format.dateTime(notice.sentAt),
                      notice.audience.label(l10n),
                      notice.recipientsCount,
                      [
                        for (final channel in notice.channels)
                          channel.label(l10n),
                      ].join(', '),
                      notice.sentBy.displayName,
                    ),
                    style: context.kezinText.bodyMedium,
                  ),
              ],
            ),
    );
  }
}
