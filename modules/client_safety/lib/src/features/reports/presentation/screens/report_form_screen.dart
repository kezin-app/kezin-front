import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart';
import 'package:client_safety/src/features/reports/domain/entities/submit_report_outcome.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/report_form/report_form_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/extensions/report_failure_text_x.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/report_form_body.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/report_form_load_state.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/report_sent_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The report form of a signed-in user (BRQ-11 S1): a category of the
/// target, 20-1000 characters, up to three screenshots, "happened offline"
/// and "Kezin may contact me". The acknowledgment with the case number and
/// the reply deadline replaces the form once the server received it; a
/// report made without a network is saved and sent later (A4).
@RoutePage()
class ReportFormScreen extends StatelessWidget implements AutoRouteWrapper {
  const ReportFormScreen({
    @queryParam this.kind,
    @queryParam this.targetId,
    @queryParam this.subject,
    @queryParam this.authorId,
    @queryParam this.authorName,
    super.key,
  });

  /// The `name` of `ReportTargetKind`; the platform when absent or unknown.
  final String? kind;
  final String? targetId;
  final String? subject;
  final String? authorId;
  final String? authorName;

  ReportTarget get _target => ReportTarget.fromPath(
    kind: kind,
    targetId: targetId,
    subject: subject,
    authorId: authorId,
    authorName: authorName,
  );

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<ReportFormBloc>(param1: _target)
          ..add(const ReportFormEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ReportFormBloc, ReportFormState>(
      listenWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus,
      listener: (context, state) {
        final status = state.submitStatus;
        if (status is ErrorStateStatus) {
          KezinSnackbar.show(
            context,
            message: status.failure.reportMessage(context),
            tone: KezinSnackbarTone.error,
          );
        } else if (state.outcome is ReportQueued) {
          KezinSnackbar.show(context, message: l10n.reportFormQueued);
          unawaited(context.router.maybePop());
        }
      },
      builder: (context, state) {
        final outcome = state.outcome;
        return Scaffold(
          appBar: KezinAppBar(title: l10n.reportFormTitle),
          body: SafeArea(
            child: switch (outcome) {
              ReportDelivered(:final receipt, :final blocked) => ReportSentView(
                receipt: receipt,
                blocked: blocked,
                photoHidden: state.depicted && state.asksDepicted(_target.kind),
                onDone: () => unawaited(context.router.maybePop()),
              ),
              _ when state.loadStatus.isSuccess => ReportFormBody(
                target: _target,
                state: state,
              ),
              _ => ReportFormLoadState(
                failure: switch (state.loadStatus) {
                  ErrorStateStatus(:final failure) => failure,
                  _ => null,
                },
                retrying: state.retrying,
                onRetry: () => context.read<ReportFormBloc>().add(
                  const ReportFormEvent.started(),
                ),
              ),
            },
          ),
        );
      },
    );
  }
}
