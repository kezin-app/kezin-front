import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file/invitation_file_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_decision/invitation_file_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_page.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The invitation file screen body (BRQ-13 S9): loading, the file, or one of
/// its states: a `403` shows "Not available for your role", a missing file
/// "Invitation file not found", no network "No connection", any other
/// failure a retry. A decided file replaces the file on screen and shows a
/// snackbar; a file decided meanwhile reloads (A24).
class InvitationFileView extends StatelessWidget {
  const InvitationFileView({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<InvitationFileDecisionBloc, InvitationFileDecisionState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final l10n = context.l10n;
          final failure = state.failure;
          final decided = state.decided;
          if (failure != null) {
            // The dialog shows the failure and stays open, except that the
            // file was decided meanwhile: it reloads.
            if (failure.isFileStale) {
              context.read<InvitationFileBloc>().add(
                const InvitationFileRefreshedEvent(),
              );
              KezinSnackbar.show(
                context,
                message: l10n.inviteFileErrorAlreadyDecided,
                tone: KezinSnackbarTone.error,
              );
            }
          } else if (decided != null && state.status is SuccessStateStatus) {
            context.read<InvitationFileBloc>().add(
              InvitationFileReplacedEvent(decided),
            );
            KezinSnackbar.show(
              context,
              message: l10n.inviteFileDecidedSnackbar,
              tone: KezinSnackbarTone.success,
            );
          }
        },
        child: BlocConsumer<InvitationFileBloc, InvitationFileState>(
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
              return InvitationFilePage(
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
            final missing = failure.isFileNotFound;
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
                    ? l10n.inviteFileNotFoundTitle
                    : offline
                    ? l10n.caseOfflineTitle
                    : l10n.caseErrorTitle,
                description: missing
                    ? l10n.inviteFileNotFoundDescription
                    : offline
                    ? l10n.caseOfflineDescription
                    : l10n.caseErrorDescription,
                actionLabel: missing ? l10n.caseBack : l10n.caseRetry,
                onAction: missing
                    ? () => context.router.maybePop()
                    : () => context.read<InvitationFileBloc>().add(
                        const InvitationFileRefreshedEvent(),
                      ),
              ),
            );
          },
        ),
      );
}
