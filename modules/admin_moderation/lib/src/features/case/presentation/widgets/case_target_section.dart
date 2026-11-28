import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_images.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_snapshot_details_view.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The target as it was when it was reported: the event card and its change
/// history, the profile with its photos, the reported message with the ones
/// around it, or the invitation (BRQ-13 S1 step 3; BRQ-11 S1 step 3, A7).
/// Links to the owner's profile and the event card go through route
/// contracts with the case id, so the profile opens with `access_reason =
/// case_review` (R7, AC8); until their modules are built the links are
/// hidden.
class CaseTargetSection extends StatelessWidget {
  const CaseTargetSection({
    required this.detail,
    required this.formatter,
    super.key,
  });

  final CaseDetail detail;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final target = detail.target;
    final snapshot = target.snapshot;
    final owner = target.owner;
    final targetId = target.id;
    final profile = owner == null || owner.isDeleted
        ? null
        : AdminUserProfileRouteContract(
            userId: owner.userId,
            caseId: detail.caseId,
          );
    final event = target.type == ReportTargetType.event && targetId != null
        ? AdminEventRouteContract(eventId: targetId, caseId: detail.caseId)
        : null;
    return KezinCaseSection(
      title: l10n.caseSectionTarget,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          KezinCaseFacts(
            facts: [
              KezinCaseFact(
                label: l10n.caseFactTargetType,
                value: target.type.label(l10n),
              ),
              if (snapshot != null)
                KezinCaseFact(
                  label: l10n.caseFactTargetTitle,
                  value: snapshot.title,
                ),
              if (owner != null)
                KezinCaseFact(
                  label: l10n.caseFactTargetOwner,
                  value: owner.displayName,
                ),
              if (snapshot != null)
                KezinCaseFact(
                  label: l10n.caseFactCaptured,
                  value: formatter.dateTime(snapshot.capturedAt),
                ),
            ],
          ),
          if (snapshot == null)
            Text(
              l10n.caseNoSnapshot,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          else ...[
            if (snapshot.isRemoved)
              KezinBanner(
                title: l10n.caseTargetRemoved,
                tone: KezinBannerTone.warning,
              ),
            CaseSnapshotDetailsView(
              type: target.type,
              details: snapshot.details,
              formatter: formatter,
            ),
            if (snapshot.images.isNotEmpty) ...[
              Semantics(
                header: true,
                child: Text(
                  l10n.caseSnapshotPhotos,
                  style: context.kezinTextEmphasized.labelLarge.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              CaseImages(
                images: snapshot.images,
                viewerTitle: l10n.caseSnapshotViewer,
              ),
            ],
          ],
          Wrap(
            spacing: KezinSpacing.spacing8,
            runSpacing: KezinSpacing.spacing8,
            children: [
              if (profile != null && context.canOpenAdminRoute(profile))
                KezinButton(
                  label: l10n.caseOpenProfile,
                  type: KezinButtonType.outlined,
                  size: KezinButtonSize.small,
                  expand: false,
                  onPressed: () => context.openAdminRoute(profile),
                ),
              if (event != null && context.canOpenAdminRoute(event))
                KezinButton(
                  label: l10n.caseOpenEvent,
                  type: KezinButtonType.outlined,
                  size: KezinButtonSize.small,
                  expand: false,
                  onPressed: () => context.openAdminRoute(event),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
