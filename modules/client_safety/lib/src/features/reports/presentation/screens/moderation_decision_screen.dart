import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/common/presentation/widgets/safety_load_state.dart';
import 'package:client_safety/src/features/reports/domain/entities/moderation_decision.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/moderation_decision/moderation_decision_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A moderation action about the user (BRQ-11 4.2, R4, AC6): the rule and
/// the facts relied on, the duration and "Appeal" within 14 days. It never
/// shows who reported.
@RoutePage()
class ModerationDecisionScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const ModerationDecisionScreen({
    @PathParam() required this.decisionId,
    super.key,
  });

  final String decisionId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<ModerationDecisionBloc>(param1: decisionId)
          ..add(const ModerationDecisionEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: KezinAppBar(title: context.l10n.decisionTitle),
    body: SafeArea(
      child: BlocBuilder<ModerationDecisionBloc, ModerationDecisionState>(
        builder: (context, state) {
          final value = state.decision;
          if (value != null) return _DecisionView(value: value);
          return SafetyLoadState(
            failure: switch (state.status) {
              ErrorStateStatus(:final failure) => failure,
              _ => null,
            },
            retrying: state.retrying,
            onRetry: () => context.read<ModerationDecisionBloc>().add(
              const ModerationDecisionEvent.started(),
            ),
          );
        },
      ),
    ),
  );
}

class _DecisionView extends StatelessWidget {
  const _DecisionView({required this.value});

  final ModerationDecision value;

  /// Opens the appeal form and reloads the decision once an appeal was filed.
  Future<void> _appeal(BuildContext context) async {
    final bloc = context.read<ModerationDecisionBloc>();
    final filed = await context.router.pushPath<bool>(
      ClientSafetyPaths.appealOf(
        value.decisionId,
        subject: AppealSubject.moderationDecision.name,
      ),
    );
    if (filed ?? false) bloc.add(const ModerationDecisionEvent.started());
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
    final appealUntil = value.appealUntil;
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        Text(
          value.title,
          style: text.headlineSmall?.copyWith(color: scheme.onSurface),
        ),
        Text(
          l10n.decisionDecidedOn(day(value.decidedAt)),
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (ends != null)
          Text(
            l10n.decisionEndsOn(day(ends)),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        const SizedBox(height: KezinSpacing.spacing16),
        Text(
          l10n.decisionRule,
          style: text.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        Text(
          '${value.ruleCode} · ${value.ruleTitle}',
          style: text.bodyLarge?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: KezinSpacing.spacing16),
        Text(
          l10n.decisionFacts,
          style: text.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        Text(
          value.facts,
          style: text.bodyLarge?.copyWith(color: scheme.onSurface),
        ),
        if (value.canAppeal)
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
                if (appealUntil != null)
                  Text(
                    l10n.decisionAppealUntil(day(appealUntil)),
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
