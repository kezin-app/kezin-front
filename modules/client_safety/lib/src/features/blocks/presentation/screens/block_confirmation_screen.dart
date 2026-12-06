import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/features/blocks/presentation/blocs/block_confirmation/block_confirmation_bloc.dart';
import 'package:client_safety/src/features/blocks/presentation/extensions/block_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Block name (BRQ-11 S3, R6): the effects, then Confirm. The block
/// applies at once; a Snackbar offers "Undo" and the screen offers "Also
/// report" (blocking is not a report). Blocking needs the network: an
/// offline attempt shows an error with Retry (A4). Moderators cannot be
/// blocked; the server's refusal is shown localized.
@RoutePage()
class BlockConfirmationScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const BlockConfirmationScreen({
    @PathParam() required this.userId,
    @queryParam this.name = '',
    @queryParam this.avatarUrl,
    super.key,
  });

  final String userId;
  final String name;
  final String? avatarUrl;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<BlockConfirmationBloc>(param1: userId),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<BlockConfirmationBloc, BlockConfirmationState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.blocked != current.blocked,
      listener: (context, state) {
        final bloc = context.read<BlockConfirmationBloc>();
        final status = state.status;
        if (status is ErrorStateStatus) {
          final failure = status.failure;
          KezinSnackbar.show(
            context,
            message: failure.blockMessage(context),
            tone: KezinSnackbarTone.error,
            actionLabel: failure.blockRetryable ? l10n.reportFormRetry : null,
            onAction: failure.blockRetryable
                ? () => bloc.add(
                    state.blocked
                        ? const BlockConfirmationEvent.undone()
                        : const BlockConfirmationEvent.confirmed(),
                  )
                : null,
          );
        } else if (state.undone) {
          unawaited(context.router.maybePop());
        } else if (state.blocked) {
          KezinSnackbar.show(
            context,
            message: l10n.blockSnackbar(name),
            actionLabel: l10n.blockUndo,
            showTimer: true,
            onAction: () => bloc.add(const BlockConfirmationEvent.undone()),
          );
        }
      },
      builder: (context, state) => Scaffold(
        appBar: KezinAppBar(title: l10n.blockScreenTitle),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(KezinSpacing.spacing16),
            children: [
              KezinBlockConfirmation(
                status: state.blocked
                    ? KezinBlockStatus.blocked
                    : KezinBlockStatus.confirm,
                title: state.blocked
                    ? l10n.blockedTitle
                    : l10n.blockConfirmTitle,
                name: name,
                avatar: resolveMediaImage(
                  avatarUrl,
                  baseUrl: Env.api.url,
                  maxWidth: mediaDecodeSize(context, 64),
                ),
                body: state.blocked ? l10n.blockedBody : l10n.blockEffects,
                confirmLabel: l10n.blockConfirm,
                onConfirm: () => context.read<BlockConfirmationBloc>().add(
                  const BlockConfirmationEvent.confirmed(),
                ),
                blocking: state.status.isLoading,
                cancelLabel: l10n.reportFormCancel,
                onCancel: () => unawaited(context.router.maybePop()),
                doneLabel: l10n.reportSentDone,
                onDone: () => unawaited(context.router.maybePop()),
                reportLabel: l10n.blockAlsoReport,
                onReport: () {
                  final router = context.router;
                  unawaited(router.maybePop());
                  unawaited(
                    router.pushPath(
                      ClientSafetyPaths.reportOf(
                        kind: ReportTargetKind.user.name,
                        targetId: userId,
                        subject: name,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
