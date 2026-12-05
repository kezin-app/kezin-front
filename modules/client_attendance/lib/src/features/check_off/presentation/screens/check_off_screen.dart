import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:client_attendance/src/features/check_off/presentation/blocs/check_off/check_off_bloc.dart';
import 'package:client_attendance/src/features/check_off/presentation/widgets/check_off_content.dart';
import 'package:client_attendance/src/features/check_off/presentation/widgets/check_off_load_state.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// «Кто был» of the Organizer's event (BRQ-06 S2, S3, A7), opened by the
/// `EventCheckOffRouteContract`: tick who came, untick mistakes (a record made
/// by a scan asks «Снять отметку по QR?» first) and save with «Готово»; the
/// screen is read-only after end + 24 h.
@RoutePage()
class CheckOffScreen extends StatelessWidget implements AutoRouteWrapper {
  const CheckOffScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<CheckOffBloc>(param1: eventId)
          ..add(const CheckOffEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void back() => unawaited(context.router.maybePop());
    return BlocListener<CheckOffBloc, CheckOffState>(
      listenWhen: (previous, next) => previous.saveStatus != next.saveStatus,
      listener: (context, state) {
        final view = state.view;
        switch (state.saveStatus) {
          case SuccessStateStatus() when view != null:
            KezinSnackbar.show(
              context,
              message: l10n.checkOffCame(
                view.summary.markedCount,
                view.summary.totalCount,
              ),
              tone: KezinSnackbarTone.success,
            );
          case ErrorStateStatus(:final failure):
            KezinSnackbar.show(
              context,
              message: failure.messageTextOrDefault(context),
              tone: KezinSnackbarTone.error,
              actionLabel: l10n.checkOffRetry,
              onAction: () =>
                  context.read<CheckOffBloc>().add(const CheckOffEvent.done()),
            );
          default:
        }
      },
      child: Scaffold(
        appBar: KezinAppBar(title: l10n.checkOffTitle, onBack: back),
        body: BlocBuilder<CheckOffBloc, CheckOffState>(
          builder: (context, state) {
            final view = state.view;
            if (view == null) {
              return CheckOffLoadState(
                failure: switch (state.status) {
                  ErrorStateStatus(:final failure) => failure,
                  _ => null,
                },
                retrying: state.retrying,
                onRetry: () => context.read<CheckOffBloc>().add(
                  const CheckOffEvent.retried(),
                ),
                onBack: back,
              );
            }
            return Column(
              children: [
                Expanded(
                  child: CheckOffContent(
                    view: view,
                    ticked: state.ticked,
                    onToggle: (item, {required ticked}) =>
                        unawaited(_toggle(context, item, ticked: ticked)),
                  ),
                ),
                if (!view.isReadOnly)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.kezinColors.surface,
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.all(KezinSpacing.spacing16),
                        child: KezinButton(
                          label: l10n.checkOffDone,
                          loading: state.saveStatus.isLoading,
                          onPressed: () => context.read<CheckOffBloc>().add(
                            const CheckOffEvent.done(),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Unticking a person recorded by a scan asks first (BRQ-06 S3 step 1,
  /// AC13); a record made by check-off alone goes without a question.
  Future<void> _toggle(
    BuildContext context,
    RosterItem item, {
    required bool ticked,
  }) async {
    final bloc = context.read<CheckOffBloc>();
    if (!ticked && item.attended && item.hasQrRecord) {
      final l10n = context.l10n;
      final confirmed = await KezinAlert.show<bool>(
        context,
        title: l10n.checkOffRemoveQrTitle,
        description: l10n.checkOffRemoveQrDescription,
        tone: KezinOverlayTone.warning,
        primaryAction: KezinOverlayAction<bool>(
          label: l10n.checkOffRemoveQrConfirm,
          value: true,
          destructive: true,
        ),
        secondaryAction: KezinOverlayAction<bool>(
          label: l10n.checkOffRemoveQrCancel,
          value: false,
        ),
      );
      if (!(confirmed ?? false)) return;
    }
    bloc.add(CheckOffEvent.toggled(item.userId, ticked: ticked));
  }
}
