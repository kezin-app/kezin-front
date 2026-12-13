import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_images.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// What the reporter said and showed: their text, who they are (a guest
/// shows the e-mail of the complaint), what they ticked and the evidence
/// images from the case's signed URLs (BRQ-13 S1 step 3; BRQ-11 R10).
class CaseReportSection extends StatelessWidget {
  const CaseReportSection({
    required this.detail,
    required this.formatter,
    this.showDescription = true,
    super.key,
  });

  final CaseDetail detail;
  final CaseFormatter formatter;

  /// False for an appeal, whose text its own section shows.
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final description = detail.description;
    final email = detail.reporterEmail;
    final offlineDate = detail.offlineDate;
    return KezinCaseSection(
      title: l10n.caseSectionReport,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          if (showDescription)
            Text(
              description ?? l10n.caseNoDescription,
              style: text.bodyMedium?.copyWith(
                color: description == null
                    ? scheme.onSurfaceVariant
                    : scheme.onSurface,
              ),
            ),
          KezinCaseFacts(
            facts: [
              KezinCaseFact(
                label: l10n.caseFactReporter,
                value: detail.reporter?.displayName ?? l10n.caseReporterGuest,
              ),
              if (email != null)
                KezinCaseFact(
                  label: l10n.caseFactReporterEmail,
                  value: email,
                ),
              KezinCaseFact(
                label: l10n.caseFactHappenedOffline,
                value: detail.happenedOffline ? l10n.caseYes : l10n.caseNo,
              ),
              if (offlineDate != null)
                KezinCaseFact(
                  label: l10n.caseFactOfflineDate,
                  value: formatter.day(offlineDate),
                ),
              KezinCaseFact(
                label: l10n.caseFactContactAllowed,
                value: detail.contactAllowed ? l10n.caseYes : l10n.caseNo,
              ),
              if (detail.isDepictedPerson)
                KezinCaseFact(
                  label: l10n.caseFactDepicted,
                  value: l10n.caseYes,
                ),
            ],
          ),
          Semantics(
            header: true,
            child: Text(
              l10n.caseSectionEvidence,
              style: context.kezinTextEmphasized.labelLarge.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          if (detail.evidence.isEmpty)
            Text(
              l10n.caseNoEvidence,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            CaseImages(
              images: detail.evidence,
              viewerTitle: l10n.caseEvidenceViewer,
            ),
        ],
      ),
    );
  }
}
