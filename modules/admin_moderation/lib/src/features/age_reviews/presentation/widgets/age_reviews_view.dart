import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/widgets/moderation_section_header.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_review_decision/age_review_decision_bloc.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_reviews/age_reviews_bloc.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/extensions/age_review_formatter.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/extensions/age_review_labels_x.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/widgets/age_review_decision_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The age reviews (BRQ-01 A14, AC10; BRQ-13 A7): the retries to register
/// with another date of birth while the identity is flagged, newest first,
/// narrowed by status. An open review is decided with "Keep refusal" or
/// "Allow registration" and a note; Support sees the table without those
/// buttons. A `403` shows "Not available for your role".
class AgeReviewsView extends StatelessWidget {
  const AgeReviewsView({super.key});

  static const _all = 'all';

  Future<void> _decide(
    BuildContext context,
    AgeReview review,
    AgeReviewDecision decision,
  ) async {
    final bloc = context.read<AgeReviewsBloc>();
    final decisionBloc = context.read<AgeReviewDecisionBloc>();
    final decided = await AgeReviewDecisionDialog.show(
      context,
      reviewId: review.reviewId,
      decision: decision,
    );
    bloc.add(const AgeReviewsRefreshedEvent());
    if (decided && context.mounted) {
      KezinSnackbar.show(
        context,
        message: decision.decidedMessage(context.l10n),
        tone: KezinSnackbarTone.success,
      );
      return;
    }
    // Decided or removed meanwhile: the list reloaded, and says why.
    final failure = decisionBloc.state.failure;
    if (!decided && failure != null && failure.isAgeReviewStale) {
      if (!context.mounted) return;
      KezinSnackbar.show(
        context,
        message: failure.ageReviewMessage(context.l10n),
        tone: KezinSnackbarTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<AgeReviewsBloc>();
    final state = context.watch<AgeReviewsBloc>().state;
    final failure = state.items.isEmpty ? state.failure : null;
    if (failure != null && failure.isForbidden) {
      return const Center(child: AdminNotAvailableState());
    }
    final offline = failure is NoConnectionFailure;
    // A load over shown rows is a refresh: its progress is the Refresh
    // button's loading state; only an empty table shows its own.
    final loading = state.status.isLoading;
    final refreshing = loading && state.items.isNotEmpty;
    final format = AgeReviewFormatter(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        ModerationSectionHeader(
          screen: ModerationScreen.ageReviews,
          title: l10n.ageReviewsTitle,
          description: l10n.ageReviewsDescription,
          recordCount: failure == null ? state.totalItems : null,
          actions: [
            KezinButton(
              label: l10n.queueRefresh,
              type: KezinButtonType.text,
              expand: false,
              loading: refreshing,
              onPressed: () => bloc.add(const AgeReviewsRefreshedEvent()),
            ),
          ],
        ),
        KezinFilterRow(
          filters: [
            KezinSelectField<String>(
              label: l10n.ageReviewsColumnStatus,
              options: [
                KezinSelectOption(value: _all, label: l10n.ageReviewsFilterAll),
                for (final status in AgeReviewStatus.values)
                  KezinSelectOption(
                    value: status.name,
                    label: status.label(l10n),
                  ),
              ],
              value: state.filter?.name ?? _all,
              onChanged: (id) => bloc.add(
                AgeReviewsFilterChangedEvent(
                  AgeReviewStatus.values.asNameMap()[id],
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.ageReviewsTableLabel,
            child: KezinTable<AgeReview>(
              rows: state.items,
              loading: loading && !refreshing,
              empty: KezinTableMessage(
                title: l10n.ageReviewsEmptyTitle,
                description: state.filter == null
                    ? l10n.ageReviewsEmptyDescription
                    : l10n.ageReviewsEmptyFilteredDescription,
              ),
              error: failure == null
                  ? null
                  : KezinTableMessage(
                      title: offline
                          ? l10n.caseOfflineTitle
                          : l10n.ageReviewsErrorTitle,
                      description: offline
                          ? l10n.caseOfflineDescription
                          : l10n.ageReviewsErrorDescription,
                      actionLabel: l10n.caseRetry,
                      onAction: () =>
                          bloc.add(const AgeReviewsRefreshedEvent()),
                    ),
              columns: [
                KezinTableColumn<AgeReview>(
                  label: l10n.ageReviewsColumnAttempted,
                  width: 136,
                  cellBuilder: (context, row) => KezinTableCell.text(
                    format.birthDate(row.attemptedDateOfBirth),
                  ),
                ),
                KezinTableColumn<AgeReview>(
                  label: l10n.ageReviewsColumnFirst,
                  width: 136,
                  cellBuilder: (context, row) => KezinTableCell.text(
                    format.birthDate(row.firstDateOfBirth),
                  ),
                ),
                KezinTableColumn<AgeReview>(
                  label: l10n.ageReviewsColumnReceived,
                  width: 144,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(format.dateTime(row.createdAt)),
                ),
                KezinTableColumn<AgeReview>(
                  label: l10n.ageReviewsColumnFlaggedUntil,
                  width: 136,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(format.date(row.flaggedUntil)),
                ),
                KezinTableColumn<AgeReview>(
                  label: l10n.ageReviewsColumnStatus,
                  width: 144,
                  // Text, not a status label: the long statuses wrap instead of
                  // being cut.
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(row.status.label(l10n)),
                ),
                // An open review offers the decisions where a decided one shows
                // what was decided.
                KezinTableColumn<AgeReview>(
                  label: l10n.ageReviewsColumnDecision,
                  width: 416,
                  flex: 1,
                  cellBuilder: (context, row) => row.isOpen && state.canDecide
                      ? KezinTableCell.custom(
                          _DecisionButtons(
                            receivedAt: format.dateTime(row.createdAt),
                            onDecide: (decision) =>
                                _decide(context, row, decision),
                          ),
                        )
                      : KezinTableCell.text(format.decision(row)),
                ),
              ],
              pagination: state.totalPages <= 1
                  ? null
                  : KezinDesktopPagination(
                      currentIndex: (state.page - 1).clamp(
                        0,
                        state.totalPages - 1,
                      ),
                      pageCount: state.totalPages,
                      rangeLabel: l10n.caseGroupPagination(
                        state.page,
                        state.totalPages,
                      ),
                      onChanged: (index) =>
                          bloc.add(AgeReviewsPageChangedEvent(index + 1)),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The two decisions of an open review. Both are final and wait for a note
/// in their dialog, so neither is the main action of the page.
class _DecisionButtons extends StatelessWidget {
  const _DecisionButtons({required this.receivedAt, required this.onDecide});

  /// When the review was received; it tells the buttons of the rows apart
  /// for screen readers.
  final String receivedAt;
  final ValueChanged<AgeReviewDecision> onDecide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: KezinSpacing.spacing8,
      runSpacing: KezinSpacing.spacing8,
      children: [
        for (final decision in AgeReviewDecision.values)
          KezinButton(
            label: decision.label(l10n),
            type: KezinButtonType.outlined,
            size: KezinButtonSize.small,
            expand: false,
            semanticLabel: decision.semantics(l10n, receivedAt),
            onPressed: () => onDecide(decision),
          ),
      ],
    );
  }
}
