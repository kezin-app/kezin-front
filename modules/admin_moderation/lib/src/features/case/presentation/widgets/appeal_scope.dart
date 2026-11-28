import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_decision/appeal_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_templates/appeal_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/automated_decisions/automated_decisions_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Provides the blocs of an `appeal` case to [child]: the appeal decision,
/// the appeal reply templates and the automated decisions of the appellant
/// ([userId]; none are read without one). It also acts on their results: a
/// decided appeal replaces the case and shows a snackbar, a case that was
/// decided or closed meanwhile is reloaded, and the automated decisions are
/// read again whenever the case is reloaded or replaced or an action was
/// applied, so the page shows what the server has now. Only a case of this
/// kind is wrapped, so no other case screen needs these blocs (BRQ-13 A4,
/// A10; BRQ-11 S4).
class AppealScope extends StatelessWidget {
  const AppealScope({required this.userId, required this.child, super.key});

  final String? userId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final userId = this.userId;
    return MultiBlocProvider(
      providers: [
        BlocProvider(lazy: false, create: (_) => sl<AppealDecisionBloc>()),
        BlocProvider(lazy: false, create: (_) => sl<AppealTemplatesBloc>()),
        BlocProvider(
          lazy: false,
          create: (_) => sl<AutomatedDecisionsBloc>()
            ..add(
              userId == null
                  ? const AutomatedDecisionsRefreshedEvent()
                  : AutomatedDecisionsStartedEvent(userId),
            ),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AppealDecisionBloc, AppealDecisionState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: (context, state) {
              final l10n = context.l10n;
              final failure = state.failure;
              final decided = state.decided;
              if (failure != null) {
                // The dialog shows the failure and stays open, except that
                // the appeal is no longer decidable: the case reloads.
                if (failure.isAppealStale) {
                  context.read<CaseBloc>().add(const CaseRefreshedEvent());
                }
              } else if (decided != null &&
                  state.status is SuccessStateStatus) {
                context.read<CaseBloc>().add(CaseReplacedEvent(decided));
                KezinSnackbar.show(
                  context,
                  message: decided.appealOutcome == AppealOutcome.upheld
                      ? l10n.caseAppealDecidedUpheld
                      : l10n.caseAppealDecidedRejected,
                  tone: KezinSnackbarTone.success,
                );
              }
            },
          ),
          BlocListener<CaseBloc, CaseState>(
            listenWhen: (previous, current) =>
                (previous.status.isLoading &&
                    current.status is SuccessStateStatus) ||
                previous.loadedAt != current.loadedAt ||
                previous.opened?.detail != current.opened?.detail,
            listener: (context, state) => context
                .read<AutomatedDecisionsBloc>()
                .add(const AutomatedDecisionsRefreshedEvent()),
          ),
          BlocListener<CaseActionBloc, CaseActionState>(
            listenWhen: (previous, current) =>
                previous.status != current.status &&
                current.status is SuccessStateStatus,
            listener: (context, state) => context
                .read<AutomatedDecisionsBloc>()
                .add(const AutomatedDecisionsRefreshedEvent()),
          ),
        ],
        child: child,
      ),
    );
  }
}
