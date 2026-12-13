import 'dart:async';

import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/event_review_reason_labels_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/event_review/event_review_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/event_review_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_action_dialog.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The review of the event of an `event_review` case (BRQ-04 S4; BRQ-13 S1,
/// R1, R3, A1, AC4): why the event is in review, its state, the 2-hour target
/// and the 24-hour maximum when they differ from the case's own (those are in
/// the head of the page), the "Always reviewed"
/// and the auto-approved markers, and for the roles that may act "Approve
/// event" and "Decline event" while the event waits, or "Keep published"
/// once the event is published and the review is a post-publication one.
/// Support reads it with no control. The reasons and deadlines come from the
/// events module, not from the case, so a failed read has its own state.
class CaseEventReviewSection extends StatelessWidget {
  const CaseEventReviewSection({
    required this.opened,
    required this.formatter,
    required this.state,
    super.key,
  });

  final OpenedCase opened;
  final CaseFormatter formatter;
  final EventReviewState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final review = state.review;
    final failure = state.failure;
    final title = review != null && review.isPublished
        ? l10n.caseEventReviewPostTitle
        : l10n.caseEventReviewTitle;
    if (review == null) {
      return KezinCaseSection(
        title: title,
        child: failure == null
            ? KezinProgress(
                type: KezinProgressType.circular,
                semanticLabel: l10n.caseEventReviewLoading,
              )
            : failure.isForbidden
            ? Text(
                l10n.caseEventReviewForbidden,
                style: context.kezinText.bodyMedium?.copyWith(
                  color: context.kezinColors.onSurfaceVariant,
                ),
              )
            : KezinBanner(
                tone: KezinBannerTone.error,
                title: l10n.caseEventReviewErrorTitle,
                message: l10n.caseEventReviewErrorDescription,
                primaryActionLabel: l10n.caseRetry,
                onPrimaryAction: () => context.read<EventReviewBloc>().add(
                  const EventReviewRefreshedEvent(),
                ),
              ),
      );
    }
    final detail = opened.detail;
    final requestedAt = review.requestedAt;
    final targetDueAt = review.targetDueAt;
    final dueAt = review.dueAt;
    // A finished case keeps the dates, with no countdown and no marker.
    final overdue = !detail.isFinished && detail.deadlines.isOverdue;
    final open =
        opened.canAct &&
        (detail.status == ReportCaseStatus.received ||
            detail.status == ReportCaseStatus.triaged);
    return KezinCaseSection(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          if (review.postReviewFlagged)
            KezinBanner(
              tone: KezinBannerTone.warning,
              title: l10n.caseEventReviewFlaggedTitle,
              message: l10n.caseEventReviewFlaggedMessage,
            )
          else if (review.isPublished)
            KezinBanner(
              title: l10n.caseEventReviewPublishedTitle,
              message: l10n.caseEventReviewPublishedMessage,
            ),
          if (review.alwaysReview)
            KezinBanner(
              title: l10n.caseEventReviewAlwaysTitle,
              message: l10n.caseEventReviewAlwaysMessage,
            ),
          KezinCaseFacts(
            facts: [
              KezinCaseFact(
                label: l10n.caseEventReviewFactState,
                value: review.state.label(l10n),
              ),
              KezinCaseFact(
                label: l10n.caseEventReviewFactReasons,
                value: review.reasons.isEmpty
                    ? l10n.caseNone
                    : review.reasons
                          .map((reason) => reason.label(l10n))
                          .join(', '),
              ),
              if (requestedAt != null)
                KezinCaseFact(
                  label: l10n.caseEventReviewFactRequested,
                  value: formatter.dateTime(requestedAt),
                ),
              if (targetDueAt != null &&
                  targetDueAt != detail.deadlines.targetDueAt)
                KezinCaseFact(
                  label: l10n.caseEventReviewFactTarget,
                  value: detail.isFinished
                      ? formatter.dateTime(targetDueAt)
                      : formatter.deadline(targetDueAt),
                ),
              if (dueAt != null && dueAt != detail.deadlines.legalDueAt)
                KezinCaseFact(
                  label: l10n.caseEventReviewFactMaximum,
                  value: detail.isFinished
                      ? formatter.dateTime(dueAt)
                      : formatter.deadline(dueAt, overdue: overdue),
                  isAlert: overdue,
                ),
            ],
          ),
          if (open)
            Wrap(
              spacing: KezinSpacing.spacing8,
              runSpacing: KezinSpacing.spacing8,
              children: [
                if (review.isUnderReview) ...[
                  KezinButton(
                    label: l10n.caseEventReviewApprove,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () => unawaited(
                      CaseActionDialog.show(
                        context,
                        detail: detail,
                        review: review,
                        decision: EventReviewDecision.approve,
                      ),
                    ),
                  ),
                  KezinButton(
                    label: l10n.caseEventReviewDecline,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () => unawaited(
                      CaseActionDialog.show(
                        context,
                        detail: detail,
                        review: review,
                        decision: EventReviewDecision.decline,
                      ),
                    ),
                  ),
                ] else if (review.isPublished)
                  KezinButton(
                    label: l10n.caseEventReviewKeep,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () => unawaited(
                      CaseActionDialog.show(
                        context,
                        detail: detail,
                        review: review,
                        decision: EventReviewDecision.keepPublished,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
