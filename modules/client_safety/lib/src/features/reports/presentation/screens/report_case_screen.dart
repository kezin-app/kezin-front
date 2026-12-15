import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/common/presentation/widgets/safety_load_state.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_case.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/report_case/report_case_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/helpers/safety_labels.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// One case of the user (BRQ-11 S2 step 2, R3, A8, AC5): the status steps
/// Received, In review, Answered, Closed, the fixed deadline and the
/// reasoned reply. "Appeal" shows while the 14-day window is open.
@RoutePage()
class ReportCaseScreen extends StatelessWidget implements AutoRouteWrapper {
  const ReportCaseScreen({@PathParam() required this.caseId, super.key});

  final String caseId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<ReportCaseBloc>(param1: caseId)
          ..add(const ReportCaseEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: KezinAppBar(title: context.l10n.caseTitle),
    body: SafeArea(
      child: BlocBuilder<ReportCaseBloc, ReportCaseState>(
        builder: (context, state) {
          final value = state.reportCase;
          if (value != null) return _CaseView(value: value);
          return SafetyLoadState(
            failure: switch (state.status) {
              ErrorStateStatus(:final failure) => failure,
              _ => null,
            },
            retrying: state.retrying,
            onRetry: () => context.read<ReportCaseBloc>().add(
              const ReportCaseEvent.started(),
            ),
          );
        },
      ),
    ),
  );
}

class _CaseView extends StatelessWidget {
  const _CaseView({required this.value});

  final ReportCase value;

  /// Opens the appeal form and reloads the case once an appeal was filed, so
  /// the "Appeal" button goes away (BRQ-11 S4).
  Future<void> _appeal(BuildContext context) async {
    final bloc = context.read<ReportCaseBloc>();
    final filed = await context.router.pushPath<bool>(
      ClientSafetyPaths.appealOf(
        value.caseId,
        subject: AppealSubject.caseReply.name,
      ),
    );
    if (filed ?? false) bloc.add(const ReportCaseEvent.started());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String when(DateTime date) =>
        DateFormat.yMMMd(locale).add_jm().format(date.toLocal());
    final reply = value.reply;
    final outcome = l10n.caseOutcomeLabel(reply?.outcome);
    final appealOutcome = l10n.appealOutcomeLabel(reply?.appealOutcome);
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        Text(
          l10n.caseNumber(value.caseNumber),
          style: text.headlineSmall?.copyWith(color: scheme.onSurface),
        ),
        Text(
          value.targetTitle,
          style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        Text(
          value.categoryLabel,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: KezinSpacing.spacing8),
        Text(
          l10n.caseStatusLabel(value.status),
          style: text.titleMedium?.copyWith(color: scheme.primary),
        ),
        Text(
          l10n.caseDeadline(when(value.dueAt)),
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: KezinSpacing.spacing24),
        Text(
          l10n.caseTimeline,
          style: text.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: KezinSpacing.spacing8),
        for (final step in value.timeline)
          Padding(
            padding: const EdgeInsets.only(bottom: KezinSpacing.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.caseStatusLabel(step.status),
                  style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                ),
                Text(
                  when(step.at),
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        if (reply != null) ...[
          const SizedBox(height: KezinSpacing.spacing12),
          Text(
            l10n.caseReply,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          if (appealOutcome != null)
            Text(
              appealOutcome,
              style: text.titleSmall?.copyWith(color: scheme.primary),
            )
          else if (outcome != null)
            Text(
              outcome,
              style: text.titleSmall?.copyWith(color: scheme.primary),
            ),
          Text(
            reply.text,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
        ],
        if (value.canAppeal)
          Padding(
            padding: const EdgeInsets.only(top: KezinSpacing.spacing24),
            child: KezinButton(
              label: l10n.caseAppeal,
              onPressed: () => unawaited(_appeal(context)),
            ),
          ),
      ],
    );
  }
}
