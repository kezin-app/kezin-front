import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/failures/request_not_found_failure.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_detail/request_detail_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/helpers/request_labels.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// One request (BRQ-02 S8 step 4, A18, R13): a status timeline with dates,
/// the reply or reason, and the actions its state allows. The actions come
/// from the server; each runs the handler its module registered in the
/// [RequestActionRegistry] (this story ships "Download" for a ready export),
/// and an action without a handler is not shown. A request that no longer
/// exists opens the list.
@RoutePage()
class RequestDetailScreen extends StatelessWidget implements AutoRouteWrapper {
  const RequestDetailScreen({@PathParam() required this.requestId, super.key});

  final String requestId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<RequestDetailBloc>(param1: requestId)
          ..add(const RequestDetailEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<RequestDetailBloc, RequestDetailState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final status = state.status;
        if (status is ErrorStateStatus &&
            status.failure is RequestNotFoundFailure) {
          KezinSnackbar.show(
            context,
            message: l10n.requestDetailNotFound,
            tone: KezinSnackbarTone.error,
          );
          // The request is gone: the list opens in its place.
          final router = context.router;
          unawaited(router.maybePop());
          unawaited(router.pushPath(ClientProfilePaths.myRequests));
        }
      },
      builder: (context, state) {
        final detail = state.detail;
        return Scaffold(
          appBar: KezinAppBar(title: l10n.requestDetailTitle),
          body: SafeArea(
            child: detail == null
                ? _LoadState(
                    failure: switch (state.status) {
                      ErrorStateStatus(:final failure) => failure,
                      LoadingStateStatus() => state.failure,
                      _ => null,
                    },
                    retrying: state.status.isLoading,
                  )
                : _Detail(detail: detail),
          ),
        );
      },
    );
  }
}

class _LoadState extends StatelessWidget {
  const _LoadState({this.failure, this.retrying = false});

  final Failure? failure;

  /// A retry runs: the failure stays on screen and Retry shows its loading
  /// state.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null || failure is RequestNotFoundFailure) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.loading,
        title: l10n.requestsLoadingTitle,
        description: l10n.ownProfileLoadingDescription,
      );
    }
    final offline = failure is NoConnectionFailure;
    return KezinAnswerPage(
      status: offline
          ? KezinAnswerPageStatus.offline
          : KezinAnswerPageStatus.error,
      title: offline ? l10n.requestsOfflineTitle : l10n.requestsErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.sessionsRetry,
      onPrimaryAction: () => context.read<RequestDetailBloc>().add(
        const RequestDetailEvent.started(),
      ),
      primaryActionLoading: retrying,
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.detail});

  final RequestDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String when(DateTime value) =>
        DateFormat.yMMMd(locale).add_jm().format(value.toLocal());
    final reply = switch (detail.replyOutcome) {
      'action_taken' => l10n.requestDetailReplyActionTaken,
      'no_violation_found' => l10n.requestDetailReplyNoViolation,
      _ => null,
    };
    final registry = RepositoryProvider.of<RequestActionRegistry>(context);
    final deadline = detail.deadlineAt;
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        Text(
          l10n.requestTypeLabel(detail.type),
          style: text.headlineSmall?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: KezinSpacing.spacing4),
        Text(
          detail.subjectLabel,
          style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: KezinSpacing.spacing4),
        Text(
          l10n.requestStatusLabel(detail.statusDetail),
          style: text.titleMedium?.copyWith(color: scheme.primary),
        ),
        if (deadline != null && detail.status == 'under_review')
          Padding(
            padding: const EdgeInsets.only(top: KezinSpacing.spacing4),
            child: Text(
              l10n.requestDetailDeadline(when(deadline)),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        const SizedBox(height: KezinSpacing.spacing24),
        Text(
          l10n.requestDetailTimeline,
          style: text.titleMedium?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: KezinSpacing.spacing8),
        for (final entry in detail.timeline)
          Padding(
            padding: const EdgeInsets.only(bottom: KezinSpacing.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.requestStatusLabel(entry.statusDetail),
                  style: text.bodyLarge?.copyWith(color: scheme.onSurface),
                ),
                Text(
                  when(entry.occurredAt),
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (entry.note case final note?)
                  Text(
                    note,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        if (detail.reason case final reason?) ...[
          const SizedBox(height: KezinSpacing.spacing12),
          Text(
            l10n.requestDetailReason,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          Text(
            reason,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
        ],
        if (reply != null) ...[
          const SizedBox(height: KezinSpacing.spacing12),
          Text(
            reply,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
        ],
        for (final action in detail.actions)
          if (action.known case final kind?)
            if (registry.handlerFor(kind) case final handler?)
              _ActionButton(
                handler: handler,
                refs: detail.refs,
                availableUntil: action.availableUntil,
              ),
      ],
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.handler,
    required this.refs,
    this.availableUntil,
  });

  final RequestActionHandler handler;
  final RequestActionRefs refs;
  final DateTime? availableUntil;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  /// The handler runs: its button shows the loading state and a second tap
  /// is ignored.
  bool _running = false;

  Future<void> _run(BuildContext context) async {
    final bloc = context.read<RequestDetailBloc>();
    setState(() => _running = true);
    var changed = false;
    try {
      changed = await widget.handler.run(context, widget.refs);
    } on Object {
      if (context.mounted) {
        KezinSnackbar.show(
          context,
          message: context.l10n.requestDetailActionFailed,
          tone: KezinSnackbarTone.error,
        );
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
    if (changed) bloc.add(const RequestDetailEvent.started());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final until = widget.availableUntil;
    return Padding(
      padding: const EdgeInsets.only(top: KezinSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing8,
        children: [
          KezinButton(
            label: widget.handler.label(context),
            loading: _running,
            onPressed: _running ? null : () => unawaited(_run(context)),
          ),
          if (until != null)
            Text(
              l10n.requestDetailActionUntil(
                DateFormat.yMMMd(locale).format(until.toLocal()),
              ),
              textAlign: TextAlign.center,
              style: context.kezinText.bodySmall?.copyWith(
                color: context.kezinColors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
