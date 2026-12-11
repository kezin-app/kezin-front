import 'dart:async';

import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_age_check/case_age_check_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_assignment/case_assignment_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_reply/case_reply_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_triage/case_triage_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_action_dialog.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_content.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_interim_dialog.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The case screen body (BRQ-13 S1 step 3): loading, the case, or one of
/// its states: a `403` shows "Not available for your role", a missing case
/// "Case not found", no network "No connection", any other failure a retry.
/// An assignment's or a triage's result is a snackbar and replaces the case
/// on screen; an S1 triage then opens the interim measure dialog.
class CaseView extends StatelessWidget {
  const CaseView({this.applyActionOnOpen = false, super.key});

  /// Open the action dialog once the case has loaded and the staff member
  /// may act on it.
  final bool applyActionOnOpen;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      if (applyActionOnOpen)
        BlocListener<CaseBloc, CaseState>(
          listenWhen: (previous, current) =>
              previous.opened == null && current.opened != null,
          listener: (context, state) {
            final opened = state.opened;
            if (opened != null && opened.canAct) {
              unawaited(
                CaseActionDialog.show(context, detail: opened.detail),
              );
            }
          },
        ),
      BlocListener<CaseTriageBloc, CaseTriageState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final l10n = context.l10n;
          final failure = state.failure;
          final triaged = state.triaged;
          if (failure != null) {
            KezinSnackbar.show(
              context,
              message: failure.triageMessage(l10n),
              tone: KezinSnackbarTone.error,
            );
          } else if (triaged != null && state.status is SuccessStateStatus) {
            context.read<CaseBloc>().add(CaseReplacedEvent(triaged));
            KezinSnackbar.show(
              context,
              message: l10n.caseTriageSaved(
                triaged.severity?.code ?? l10n.queueNoSeverity,
              ),
            );
            // S1: the interim measure is due at once; the dialog cannot be
            // skipped without the explicit "Apply later" (BRQ-13 S1 step 4).
            if (triaged.isInterimMeasurePending) {
              unawaited(CaseInterimFlow.run(context));
            }
          }
        },
      ),
      BlocListener<CaseActionBloc, CaseActionState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final l10n = context.l10n;
          final failure = state.failure;
          final applied = state.applied;
          if (failure != null) {
            // The dialog shows every failure on its fields, except that the
            // event changed meanwhile: it closes and the case reloads.
            if (failure.isActionStateConflict) {
              context.read<CaseBloc>().add(const CaseRefreshedEvent());
              KezinSnackbar.show(
                context,
                message: l10n.caseActionErrorConflict,
                tone: KezinSnackbarTone.error,
              );
            }
          } else if (applied != null && state.status is SuccessStateStatus) {
            final detail = applied.detail;
            context.read<CaseBloc>().add(
              detail == null
                  ? const CaseRefreshedEvent()
                  : CaseReplacedEvent(detail),
            );
            final followUpFailure = applied.followUpFailure;
            KezinSnackbar.show(
              context,
              message: followUpFailure == null
                  ? l10n.caseActionApplied(applied.action.type.label(l10n))
                  : l10n.caseActionFollowUpFailed(
                      followUpFailure.actionMessage(l10n),
                    ),
              tone: followUpFailure == null
                  ? KezinSnackbarTone.success
                  : KezinSnackbarTone.error,
            );
          }
        },
      ),
      BlocListener<CaseAgeCheckBloc, CaseAgeCheckState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final l10n = context.l10n;
          final failure = state.failure;
          final applied = state.applied;
          if (failure != null) {
            // The dialog shows every failure on its fields, except that the
            // check was decided meanwhile: it closes and the case reloads.
            if (failure.isAgeCheckStale) {
              context.read<CaseBloc>().add(const CaseRefreshedEvent());
              KezinSnackbar.show(
                context,
                message: l10n.caseAgeCheckErrorNotPending,
                tone: KezinSnackbarTone.error,
              );
            }
          } else if (applied != null && state.status is SuccessStateStatus) {
            final detail = applied.detail;
            context.read<CaseBloc>().add(
              detail == null
                  ? const CaseRefreshedEvent()
                  : CaseReplacedEvent(detail),
            );
            final outcome = applied.action.ageCheckOutcome;
            KezinSnackbar.show(
              context,
              message: l10n.caseAgeCheckRecorded(
                outcome == null ? '' : outcome.label(l10n),
              ),
              tone: KezinSnackbarTone.success,
            );
          }
        },
      ),
      BlocListener<CaseReplyBloc, CaseReplyState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final l10n = context.l10n;
          final failure = state.failure;
          final replied = state.replied;
          if (failure != null) {
            // The form shows the failure and keeps the text; a case that
            // cannot be answered any more is reloaded.
            if (failure.isReplyStale) {
              context.read<CaseBloc>().add(const CaseRefreshedEvent());
            }
          } else if (replied != null && state.status is SuccessStateStatus) {
            context.read<CaseBloc>().add(CaseReplacedEvent(replied));
            KezinSnackbar.show(
              context,
              message: replied.kind == ReportCaseKind.guestComplaint
                  ? l10n.caseReplySentSnackbarGuest
                  : state.toGroup
                  ? l10n.caseReplySentSnackbarGroup
                  : l10n.caseReplySentSnackbar,
              tone: KezinSnackbarTone.success,
            );
          }
        },
      ),
      BlocListener<CaseAssignmentBloc, CaseAssignmentState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final l10n = context.l10n;
          final failure = state.failure;
          final assigned = state.assigned;
          if (failure != null) {
            KezinSnackbar.show(
              context,
              message: failure.assignmentMessage(l10n),
              tone: KezinSnackbarTone.error,
            );
          } else if (assigned != null && state.status is SuccessStateStatus) {
            // The answer shows at once; the reload brings the rest of the
            // case (history, deadlines) the assignment changed.
            context.read<CaseBloc>()
              ..add(CaseReplacedEvent(assigned))
              ..add(const CaseRefreshedEvent());
            final assignee = assigned.assignee;
            KezinSnackbar.show(
              context,
              message: assignee == null
                  ? l10n.caseUnassigned
                  : l10n.caseAssignedTo(assignee.displayName),
            );
          }
        },
      ),
    ],
    child: BlocConsumer<CaseBloc, CaseState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.failure != null &&
          current.opened != null,
      listener: (context, state) => KezinSnackbar.show(
        context,
        message: state.failure?.messageTextOrDefault(context) ?? '',
        tone: KezinSnackbarTone.error,
      ),
      builder: (context, state) {
        final l10n = context.l10n;
        final opened = state.opened;
        final failure = state.failure;
        if (opened != null) {
          return CaseContent(
            opened: opened,
            loadedAt: state.loadedAt ?? DateTime.now(),
            refreshing: state.status.isLoading,
          );
        }
        if (failure == null) {
          return Center(
            child: KezinProgress(
              type: KezinProgressType.circular,
              semanticLabel: l10n.caseLoading,
            ),
          );
        }
        if (failure.isForbidden) {
          return const Center(child: AdminNotAvailableState());
        }
        final missing = failure.isCaseNotFound;
        final offline = failure is NoConnectionFailure;
        return Center(
          child: KezinStateView(
            expandAction: false,
            type: missing
                ? KezinStateViewType.empty
                : offline
                ? KezinStateViewType.offline
                : KezinStateViewType.error,
            title: missing
                ? l10n.caseNotFoundTitle
                : offline
                ? l10n.caseOfflineTitle
                : l10n.caseErrorTitle,
            description: missing
                ? l10n.caseNotFoundDescription
                : offline
                ? l10n.caseOfflineDescription
                : l10n.caseErrorDescription,
            actionLabel: missing ? l10n.caseBack : l10n.caseRetry,
            onAction: missing
                ? () => context.router.maybePop()
                : () => context.read<CaseBloc>().add(
                    const CaseRefreshedEvent(),
                  ),
          ),
        );
      },
    ),
  );
}
