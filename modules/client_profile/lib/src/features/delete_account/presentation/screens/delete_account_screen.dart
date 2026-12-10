import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/presentation/blocs/delete_account/delete_account_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Deleting the account (BRQ-02 S5, R7, AC8, A7): what will happen, then a
/// Dialog to confirm (irreversible). When the deletion is requested the
/// client app is told through the `AccountDeletionHandler` with the latest date
/// of erasure; it ends the session and shows the deletion-pending state
/// (BRQ-01 A19).
@RoutePage()
class DeleteAccountScreen extends StatelessWidget implements AutoRouteWrapper {
  const DeleteAccountScreen({@queryParam this.reason, super.key});

  /// The `name` of `DeleteAccountReason`; a request of the user when absent or
  /// unknown.
  final String? reason;

  DeleteAccountReason get _reason =>
      DeleteAccountReason.values.asNameMap()[reason] ??
      DeleteAccountReason.userRequest;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<DeleteAccountBloc>(
      param1: switch (_reason) {
        DeleteAccountReason.userRequest => DeletionReason.userRequest,
        DeleteAccountReason.consentWithdrawn => DeletionReason.consentWithdrawn,
      },
    )..add(const DeleteAccountEvent.started()),
    child: this,
  );

  Future<void> _confirm(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<DeleteAccountBloc>();
    await KezinAlert.show<void>(
      context,
      title: l10n.deleteAccountDialogTitle,
      description: l10n.deleteAccountDialogMessage,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: l10n.deleteAccountConfirm,
        destructive: true,
        onPressed: () => bloc.add(const DeleteAccountEvent.confirmed()),
      ),
      secondaryAction: KezinOverlayAction(label: l10n.dismiss),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<DeleteAccountBloc, DeleteAccountState>(
      listenWhen: (previous, current) =>
          previous.requested != current.requested ||
          previous.requestStatus != current.requestStatus,
      listener: (context, state) {
        final requested = state.requested;
        if (requested != null) {
          unawaited(
            context.read<AccountDeletionHandler>().onDeletionRequested(
              requested.dueOn,
            ),
          );
          return;
        }
        final status = state.requestStatus;
        if (status is ErrorStateStatus) {
          KezinSnackbar.show(
            context,
            message: status.failure.messageTextOrDefault(context),
            tone: KezinSnackbarTone.error,
          );
        }
      },
      builder: (context, state) {
        final preview = state.preview;
        return Scaffold(
          appBar: KezinAppBar(title: l10n.deleteAccountTitle),
          bottomNavigationBar: preview == null
              ? null
              : _DeleteActions(
                  deleting: state.requestStatus.isLoading,
                  onDelete: () => unawaited(_confirm(context)),
                ),
          body: SafeArea(
            child: preview == null
                ? _PreviewState(
                    failure: switch (state.previewStatus) {
                      ErrorStateStatus(:final failure) => failure,
                      LoadingStateStatus() => state.previewFailure,
                      _ => null,
                    },
                    retrying: state.previewStatus.isLoading,
                  )
                : _Consequences(preview: preview),
          ),
        );
      },
    );
  }
}

class _PreviewState extends StatelessWidget {
  const _PreviewState({this.failure, this.retrying = false});

  final Failure? failure;

  /// A retry runs: the failure stays on screen and Retry shows its loading
  /// state.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.loading,
        title: l10n.deleteAccountLoadingTitle,
        description: l10n.ownProfileLoadingDescription,
      );
    }
    final offline = failure is NoConnectionFailure;
    return KezinAnswerPage(
      status: offline
          ? KezinAnswerPageStatus.offline
          : KezinAnswerPageStatus.error,
      title: offline ? l10n.sessionsOfflineTitle : l10n.deleteAccountErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.sessionsRetry,
      onPrimaryAction: () => context.read<DeleteAccountBloc>().add(
        const DeleteAccountEvent.started(),
      ),
      primaryActionLoading: retrying,
    );
  }
}

class _Consequences extends StatelessWidget {
  const _Consequences({required this.preview});

  final DeletionPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final lines = [
      l10n.deleteAccountEvents(
        preview.futureOrganizedEvents,
        preview.notifiedParticipants,
      ),
      l10n.deleteAccountJoins(preview.activeJoins, preview.waitlistEntries),
      l10n.deleteAccountErasure(preview.erasureWorkingDays),
      l10n.deleteAccountDeletedUser,
    ];
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        Text(
          l10n.deleteAccountHeadline,
          style: text.headlineSmall?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: KezinSpacing.spacing12),
        Text(
          l10n.deleteAccountIntro,
          style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: KezinSpacing.spacing16),
        KezinListGroup(
          children: [
            for (final line in lines)
              KezinSettingsRow(
                title: line,
                accessory: KezinSettingsAccessory.none,
              ),
          ],
        ),
      ],
    );
  }
}

/// The sticky actions (Figma `Последствия удаления`): the destructive Delete
/// and a text button that offers the data export first (S5 step 1, S6).
class _DeleteActions extends StatelessWidget {
  const _DeleteActions({required this.deleting, required this.onDelete});

  final bool deleting;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: context.kezinColors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing16,
            vertical: KezinSpacing.spacing12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing8,
            children: [
              KezinButton(
                label: l10n.deleteAccountAction,
                tone: KezinActionTone.destructive,
                loading: deleting,
                onPressed: deleting ? null : onDelete,
              ),
              KezinButton(
                label: l10n.deleteAccountDownloadFirst,
                type: KezinButtonType.text,
                onPressed: deleting
                    ? null
                    : () => unawaited(
                        context.router.pushPath(ClientProfilePaths.dataExport),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
