import 'dart:async';

import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/automated_decisions/automated_decisions_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/appeal_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_action_dialog.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The automated decisions of the appellant (Approval-only joining,
/// invitation cooldown, auto-hide) from the reports module, with the metric
/// that crossed its threshold, when each applied and ended, and for the
/// roles that may act "Lift" on a decision still in effect, which is the
/// `lift_automated_decision` action (BRQ-11 S4, R7, AC9; BRQ-13 S3 step 2).
/// Support reads the list with no control. A failed read has its own
/// retry; a lifted decision stays listed as a record, with no edit or
/// delete (R6).
class CaseAutomatedDecisionsSection extends StatelessWidget {
  const CaseAutomatedDecisionsSection({
    required this.opened,
    required this.formatter,
    super.key,
  });

  final OpenedCase opened;
  final CaseFormatter formatter;

  bool get _canLift =>
      opened.canAct &&
      opened.detail.status != ReportCaseStatus.closed &&
      opened.detail.status != ReportCaseStatus.answered;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final state = context.watch<AutomatedDecisionsBloc>().state;
    final failure = state.failure;
    final decisions = state.decisions;
    return KezinCaseSection(
      title: l10n.caseAutomatedTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          Text(
            l10n.caseAutomatedIntro,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (state.userId == null)
            Text(
              l10n.caseAutomatedNoUser,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          else if (state.status.isLoading && decisions.isEmpty)
            KezinProgress(
              type: KezinProgressType.circular,
              semanticLabel: l10n.caseAutomatedLoading,
            )
          else if (failure != null && decisions.isEmpty && failure.isForbidden)
            Text(
              l10n.caseAutomatedForbidden,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          else if (failure != null && decisions.isEmpty)
            KezinBanner(
              tone: KezinBannerTone.error,
              title: l10n.caseAutomatedErrorTitle,
              message: l10n.caseAutomatedErrorDescription,
              primaryActionLabel: l10n.caseRetry,
              onPrimaryAction: () => context.read<AutomatedDecisionsBloc>().add(
                const AutomatedDecisionsRefreshedEvent(),
              ),
            )
          else
            KezinCaseTimeline(
              label: l10n.caseAutomatedListLabel,
              emptyLabel: l10n.caseAutomatedEmpty,
              entries: [
                for (final decision in decisions)
                  KezinCaseTimelineEntry(
                    statusLabel: l10n.caseAutomatedLine(
                      decision.type.label(l10n),
                      decision.isLifted
                          ? l10n.caseAutomatedStatusLifted
                          : l10n.caseAutomatedStatusApplied,
                    ),
                    timeLabel: formatter.dateTime(decision.appliedAt),
                    detailLabel: _metricOf(l10n, decision),
                    detailLabels: _linesOf(l10n, decision),
                    trailing: _canLift && !decision.isLifted
                        ? KezinButton(
                            label: l10n.caseAutomatedLift,
                            type: KezinButtonType.text,
                            size: KezinButtonSize.small,
                            expand: false,
                            semanticLabel: l10n.caseAutomatedLiftSemantics(
                              decision.type.label(l10n),
                            ),
                            onPressed: () => unawaited(
                              CaseActionDialog.show(
                                context,
                                detail: opened.detail,
                                lifts: decision,
                              ),
                            ),
                          )
                        : null,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  static String _metricOf(
    AdminModerationLocalizations l10n,
    AutomatedDecision decision,
  ) => switch (decision.unit) {
    AutomatedDecisionUnit.percent => l10n.caseAutomatedMetricPercent(
      decision.metricValue,
      decision.threshold,
    ),
    AutomatedDecisionUnit.count => l10n.caseAutomatedMetricCount(
      decision.metricValue,
      decision.threshold,
    ),
  };

  List<String> _linesOf(
    AdminModerationLocalizations l10n,
    AutomatedDecision decision,
  ) {
    final endsAt = decision.endsAt;
    final liftedAt = decision.liftedAt;
    return [
      if (endsAt != null && !decision.isLifted)
        l10n.caseAutomatedEnds(formatter.dateTime(endsAt)),
      if (liftedAt != null &&
          decision.liftReason == ActionLiftReason.appealUpheld)
        l10n.caseAutomatedLiftedByAppeal(formatter.dateTime(liftedAt)),
      if (liftedAt != null &&
          decision.liftReason != ActionLiftReason.appealUpheld)
        l10n.caseAutomatedLiftedByModerator(formatter.dateTime(liftedAt)),
    ];
  }
}
