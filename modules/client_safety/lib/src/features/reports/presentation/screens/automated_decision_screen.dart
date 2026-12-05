import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/config/router/client_safety_router.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/common/presentation/widgets/safety_load_state.dart';
import 'package:client_safety/src/features/reports/domain/entities/automated_decision.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/automated_decision/automated_decision_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/helpers/safety_labels.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The notice of an automated measure (BRQ-11 S4 step 1, R7, AC8): what
/// changed, the metric against its threshold, the duration or how to lift
/// it, and "Appeal" while it applies. Once appealed it shows the appeal's
/// status and outcome and opens the appeal case (S4 step 4).
@RoutePage()
class AutomatedDecisionScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AutomatedDecisionScreen({required this.decisionId, super.key});

  final String decisionId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<AutomatedDecisionBloc>(param1: decisionId)
          ..add(const AutomatedDecisionEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: KezinAppBar(title: context.l10n.automatedDecisionTitle),
    body: SafeArea(
      child: BlocBuilder<AutomatedDecisionBloc, AutomatedDecisionState>(
        builder: (context, state) {
          final value = state.decision;
          if (value != null) return _AutomatedDecisionView(value: value);
          return SafetyLoadState(
            failure: switch (state.status) {
              ErrorStateStatus(:final failure) => failure,
              _ => null,
            },
            retrying: state.retrying,
            onRetry: () => context.read<AutomatedDecisionBloc>().add(
              const AutomatedDecisionEvent.started(),
            ),
          );
        },
      ),
    ),
  );
}

class _AutomatedDecisionView extends StatelessWidget {
  const _AutomatedDecisionView({required this.value});

  final AutomatedDecision value;

  /// Opens the appeal form pre-filled with the decision and reloads the
  /// notice once an appeal was filed (S4 step 2).
  Future<void> _appeal(BuildContext context) async {
    final bloc = context.read<AutomatedDecisionBloc>();
    final filed = await context.router.push<bool>(
      AppealFormRoute(
        contract: AppealRouteContract(
          appealCaseId: value.decisionId,
          subject: AppealSubject.automatedDecision,
        ),
      ),
    );
    if (filed ?? false) bloc.add(const AutomatedDecisionEvent.started());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String day(DateTime date) =>
        DateFormat.yMMMd(locale).format(date.toLocal());
    final ends = value.endsAt;
    final lifted = value.liftedAt;
    final metricLabel = value.metricLabel;
    final comparison = value.comparisonText;
    final appealCaseId = value.appealCaseId;
    final appealStatus = value.appealStatus;
    final appealOutcome = l10n.appealOutcomeLabel(value.appealOutcome);
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        Text(
          value.title,
          style: text.headlineSmall?.copyWith(color: scheme.onSurface),
        ),
        Text(
          value.isLifted && lifted != null
              ? l10n.automatedDecisionLiftedOn(day(lifted))
              : l10n.automatedDecisionAppliedOn(day(value.appliedAt)),
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (!value.isLifted && ends != null)
          Text(
            l10n.decisionEndsOn(day(ends)),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        const SizedBox(height: KezinSpacing.spacing16),
        Text(
          l10n.automatedDecisionWhatChanged,
          style: text.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        Text(
          value.explanation,
          style: text.bodyLarge?.copyWith(color: scheme.onSurface),
        ),
        if (metricLabel != null && comparison != null) ...[
          const SizedBox(height: KezinSpacing.spacing16),
          Text(
            l10n.automatedDecisionWhy,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          Text(
            metricLabel,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
          Text(
            comparison,
            style: text.titleLarge?.copyWith(color: scheme.onSurface),
          ),
        ],
        if (!value.isLifted) ...[
          const SizedBox(height: KezinSpacing.spacing16),
          Text(
            l10n.automatedDecisionHowToLift,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          Text(
            value.howToLift,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
        ],
        if (appealCaseId != null) ...[
          const SizedBox(height: KezinSpacing.spacing24),
          Text(
            l10n.automatedDecisionAppeal,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          Text(
            appealOutcome ??
                (appealStatus == null
                    ? l10n.caseStatusOther
                    : l10n.caseStatusLabel(appealStatus)),
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
          if (appealOutcome == null)
            Text(
              l10n.automatedDecisionReviewNote,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          const SizedBox(height: KezinSpacing.spacing8),
          KezinButton(
            label: l10n.automatedDecisionOpenAppeal,
            type: KezinButtonType.outlined,
            onPressed: () => context.openClientRoute(
              ReportCaseRouteContract(appealCaseId),
            ),
          ),
        ] else if (value.canAppeal)
          Padding(
            padding: const EdgeInsets.only(top: KezinSpacing.spacing24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing8,
              children: [
                KezinButton(
                  label: l10n.caseAppeal,
                  onPressed: () => unawaited(_appeal(context)),
                ),
                Text(
                  l10n.automatedDecisionReviewNote,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
