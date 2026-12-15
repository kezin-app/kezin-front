import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_assignment_bar.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The case's own facts: kind, source, severity, category, assignee and dates
/// (BRQ-13 S1 step 3), with the assignment controls for the roles that have
/// them. The status and the deadlines are in the head of the page.
class CaseOverviewSection extends StatelessWidget {
  const CaseOverviewSection({
    required this.opened,
    required this.formatter,
    super.key,
  });

  final OpenedCase opened;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = opened.detail;
    final deadlines = detail.deadlines;
    final category = detail.category;
    final triaged = detail.isSeverityTriaged;
    final severity = triaged ? detail.severity : null;
    // Until a triage the severity of the case is the category default, shown
    // as a suggestion only (BRQ-13 A5).
    final suggested =
        detail.severityGuidance.suggestedSeverity ??
        (triaged ? null : detail.severity);
    final review = detail.reviewDueAt;
    final outcome = detail.outcome;
    // An event review has no category of its own.
    final isReview = detail.kind == ReportCaseKind.eventReview;
    final group = detail.group;
    final groupPath = group == null
        ? null
        : switch (group.kind) {
            CaseGroupKind.target => AdminModerationNavigationPaths.groupOf(
              group.groupId,
            ),
            CaseGroupKind.invitationSender =>
              AdminModerationNavigationPaths.fileOf(group.groupId),
          };
    return KezinCaseSection(
      title: l10n.caseSectionOverview,
      divider: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing16,
        children: [
          KezinCaseFacts(
            facts: [
              KezinCaseFact(
                label: l10n.caseFactKind,
                value: detail.kind.label(l10n),
              ),
              KezinCaseFact(
                label: l10n.caseFactSource,
                value: detail.source.label(l10n),
              ),
              KezinCaseFact(
                label: l10n.caseFactSeverity,
                value: severity == null
                    ? l10n.caseSeverityNotSet
                    : severity.name.toUpperCase(),
              ),
              if (suggested != null && suggested != severity)
                KezinCaseFact(
                  label: l10n.caseFactSuggestedSeverity,
                  value: suggested.name.toUpperCase(),
                ),
              if (!isReview)
                KezinCaseFact(
                  label: l10n.caseFactCategory,
                  value: category == null
                      ? l10n.queueNoCategory
                      : reportCategoryLabel(l10n, category.code),
                ),
              KezinCaseFact(
                label: l10n.caseFactAssignee,
                value: detail.assignee?.displayName ?? l10n.queueUnassigned,
              ),
              KezinCaseFact(
                label: l10n.caseFactReceived,
                value: formatter.dateTime(deadlines.createdAt),
              ),
              if (detail.isFinished)
                KezinCaseFact(
                  label: detail.isAppeal
                      ? l10n.caseAppealFactMaximum
                      : l10n.caseFactLegalDeadline,
                  value: formatter.dateTime(deadlines.legalDueAt),
                ),
              if (!detail.isFinished &&
                  review != null &&
                  review != deadlines.legalDueAt)
                KezinCaseFact(
                  label: l10n.caseFactReviewDue,
                  value: formatter.deadline(review),
                ),
              if (outcome != null)
                KezinCaseFact(
                  label: l10n.caseFactOutcome,
                  value: outcome.label(l10n),
                ),
              if (detail.isBadFaith)
                KezinCaseFact(
                  label: l10n.caseFactBadFaith,
                  value: l10n.caseYes,
                ),
              if (group != null)
                KezinCaseFact(
                  label: l10n.caseFactGroup,
                  value: group.kind == CaseGroupKind.target
                      ? l10n.caseGroupValue(group.memberCount)
                      : l10n.caseInvitationFileValue(group.memberCount),
                ),
            ],
          ),
          Wrap(
            spacing: KezinSpacing.spacing8,
            runSpacing: KezinSpacing.spacing8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CaseAssignmentBar(opened: opened),
              if (groupPath != null)
                KezinButton(
                  label: group?.kind == CaseGroupKind.target
                      ? l10n.caseOpenGroup
                      : l10n.caseOpenInvitationFile,
                  type: KezinButtonType.text,
                  size: KezinButtonSize.small,
                  expand: false,
                  onPressed: () => context.openAdminPath(groupPath),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
