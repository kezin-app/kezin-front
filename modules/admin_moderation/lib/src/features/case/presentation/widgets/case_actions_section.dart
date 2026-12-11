import 'dart:async';

import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_options.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/action_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_action_dialog.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_age_check_dialog.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The moderation actions on the case: "Apply action" for the roles that
/// may act, and the actions already taken as immutable records with their
/// rule, reason, dates, evidence and who made them (BRQ-13 S2 step 4, R6).
/// A measure still in effect has "Restore"; there is no edit or delete.
class CaseActionsSection extends StatelessWidget {
  const CaseActionsSection({
    required this.opened,
    required this.formatter,
    this.eventReview,
    this.isMainStep = true,
    super.key,
  });

  final OpenedCase opened;
  final CaseFormatter formatter;

  /// The review of the event of an `event_review` case: an action on the
  /// event expects the state it shows, not the one of the snapshot.
  final EventReview? eventReview;

  /// Whether this is the next step of the case: its button is filled.
  final bool isMainStep;

  CaseDetail get _detail => opened.detail;

  /// Actions are offered while the case is open and the target has
  /// something to act on.
  bool get _canApply =>
      opened.canAct &&
      _detail.status != ReportCaseStatus.closed &&
      ActionOptions.forTarget(_detail.target).isNotEmpty;

  bool get _canRestore =>
      opened.canAct && _detail.status != ReportCaseStatus.closed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = _detail;
    return KezinCaseSection(
      title: l10n.caseSectionActions,
      trailing: _canApply
          ? KezinButton(
              label: l10n.caseActionApplyButton,
              type: isMainStep
                  ? KezinButtonType.primary
                  : KezinButtonType.outlined,
              size: KezinButtonSize.small,
              expand: false,
              onPressed: () => unawaited(
                CaseActionDialog.show(
                  context,
                  detail: detail,
                  review: eventReview,
                ),
              ),
            )
          : null,
      child: KezinCaseTimeline(
        label: l10n.caseActionsLabel,
        emptyLabel: l10n.caseNoActions,
        entries: [
          for (final action in detail.actions)
            KezinCaseTimelineEntry(
              statusLabel: action.isInterim
                  ? l10n.caseActionLineInterim(
                      action.type.label(l10n),
                      action.status.label(l10n),
                    )
                  : l10n.caseActionLine(
                      action.type.label(l10n),
                      action.status.label(l10n),
                    ),
              timeLabel: formatter.dateTime(action.createdAt),
              actorLabel: action.actor?.displayName ?? l10n.caseTimelineSystem,
              detailLabel: _detailOf(l10n, action),
              detailLabels: _linesOf(l10n, action),
              trailing: _canRestore && action.isAgeCheckPending
                  ? KezinButton(
                      label: l10n.caseAgeCheckButton,
                      type: KezinButtonType.outlined,
                      size: KezinButtonSize.small,
                      expand: false,
                      semanticLabel: l10n.caseAgeCheckSemantics(
                        action.type.label(l10n),
                      ),
                      onPressed: () => unawaited(
                        CaseAgeCheckDialog.show(
                          context,
                          detail: detail,
                          suspension: action,
                        ),
                      ),
                    )
                  : _canRestore && action.isRevertible
                  ? KezinButton(
                      label: l10n.caseActionRestoreButton,
                      type: KezinButtonType.text,
                      size: KezinButtonSize.small,
                      expand: false,
                      semanticLabel: l10n.caseActionRestoreSemantics(
                        action.type.label(l10n),
                      ),
                      onPressed: () => unawaited(
                        CaseActionDialog.show(
                          context,
                          detail: detail,
                          restores: action,
                        ),
                      ),
                    )
                  : null,
            ),
        ],
      ),
    );
  }

  static String? _detailOf(
    AdminModerationLocalizations l10n,
    CaseAction action,
  ) {
    final rule = action.ruleCode;
    final reason = action.reason;
    if (rule != null && reason != null) {
      return l10n.caseActionDetail(rule, reason);
    }
    return rule ?? reason;
  }

  /// The dates, the restriction, the evidence reference, the authority
  /// order, what the action restores and whether the owner module did not
  /// apply it.
  List<String> _linesOf(AdminModerationLocalizations l10n, CaseAction action) {
    final startsAt = action.startsAt;
    final endsAt = action.endsAt;
    final kind = action.restrictionKind;
    final evidence = action.evidenceRef;
    final order = action.authorityOrderRef;
    final rejectedAt = action.rejectedAt;
    final reverted = _detail.actions
        .where((other) => other.id == action.revertsActionId)
        .firstOrNull;
    final dueAt = action.ageCheckDueAt;
    final outcome = action.ageCheckOutcome;
    return [
      if (kind != null) l10n.caseActionRestriction(kind.label(l10n)),
      if (startsAt != null && endsAt != null)
        l10n.caseActionFromTo(
          formatter.dateTime(startsAt),
          formatter.dateTime(endsAt),
        )
      else if (startsAt != null && action.status == CaseActionStatus.scheduled)
        l10n.caseActionScheduledFor(formatter.dateTime(startsAt)),
      if (action.isSuspectedMinor) ...[
        if (dueAt != null && outcome == null)
          l10n.caseAgeCheckDue(formatter.dateTime(dueAt)),
        l10n.caseAgeCheckEffects,
        if (outcome != null)
          switch (outcome) {
            AgeCheckOutcome.refuted => l10n.caseAgeCheckOutcomeRefuted,
            AgeCheckOutcome.confirmedMinor => l10n.caseAgeCheckOutcomeConfirmed,
            AgeCheckOutcome.expired => l10n.caseAgeCheckOutcomeExpired(
              dueAt == null ? '' : formatter.dateTime(dueAt),
            ),
          },
      ],
      if (evidence != null) l10n.caseActionEvidence(evidence),
      if (order != null) l10n.caseActionAuthorityOrder(order),
      if (reverted != null)
        l10n.caseActionRestoreDialogDescription(reverted.type.label(l10n)),
      if (rejectedAt != null)
        l10n.caseActionRejected(formatter.dateTime(rejectedAt)),
    ];
  }
}
