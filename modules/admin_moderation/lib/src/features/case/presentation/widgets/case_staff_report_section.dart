import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_images.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// What staff found when they registered the case themselves (BRQ-13 4.3):
/// their description, who registered it and any images. It has no reporter,
/// so none of a report's facts apply.
class CaseStaffReportSection extends StatelessWidget {
  const CaseStaffReportSection({required this.detail, super.key});

  final CaseDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final description = detail.description;
    final registeredBy = detail.timeline.firstOrNull?.actor?.displayName;
    return KezinCaseSection(
      title: l10n.caseSectionStaffReport,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          if (description != null)
            Text(
              description,
              style: context.kezinText.bodyMedium?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          KezinCaseFacts(
            facts: [
              KezinCaseFact(
                label: l10n.caseFactRegisteredBy,
                value: registeredBy ?? l10n.caseReporterStaff,
              ),
            ],
          ),
          if (detail.evidence.isNotEmpty)
            CaseImages(
              images: detail.evidence,
              viewerTitle: l10n.caseEvidenceViewer,
            ),
        ],
      ),
    );
  }
}
