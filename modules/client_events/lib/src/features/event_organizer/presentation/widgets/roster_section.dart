import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/release_not_yet_allowed_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/rules/release_window.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/roster/roster_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Who is going and who confirmed (BRQ-05 S4 step 2), with the release of
/// unconfirmed seats from start − 2 h (step 3, R8, AC11). Needs a
/// [RosterBloc] above it.
class RosterSection extends StatelessWidget {
  const RosterSection({this.clock = DateTime.now, super.key});

  /// The current time; replaced in tests.
  final DateTime Function() clock;

  Future<void> _release(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<RosterBloc>();
    final confirmed = await KezinAlert.show<bool>(
      context,
      title: l10n.eventReleaseTitle,
      description: l10n.eventReleaseDescription,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: l10n.eventReleaseConfirm,
        value: true,
        destructive: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: l10n.eventReleaseCancel,
        value: false,
      ),
    );
    if (confirmed ?? false) bloc.add(const RosterEvent.releaseRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<RosterBloc, RosterState>(
      listenWhen: (previous, current) =>
          previous.releaseStatus != current.releaseStatus,
      listener: (context, state) {
        final status = state.releaseStatus;
        if (status is SuccessStateStatus) {
          KezinSnackbar.show(
            context,
            message: l10n.eventReleaseDone(state.released?.released ?? 0),
            tone: KezinSnackbarTone.success,
          );
        } else if (status is ErrorStateStatus) {
          KezinSnackbar.show(
            context,
            message: status.failure is ReleaseNotYetAllowedFailure
                ? l10n.eventReleaseNotYet
                : status.failure.messageTextOrDefault(context),
            tone: KezinSnackbarTone.error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<RosterBloc>();
        final canRelease =
            ReleaseWindow.isOpen(bloc.startAt, clock()) &&
            state.unconfirmedCount > 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing8,
          children: [
            Text(
              l10n.eventRosterTitle,
              style: context.kezinTextEmphasized.titleMedium,
            ),
            switch (state.status) {
              ErrorStateStatus() => KezinCallout(
                title: l10n.eventRosterLoadError,
                primaryActionLabel: l10n.eventRosterRetry,
                onPrimaryAction: () => bloc.add(const RosterEvent.started()),
              ),
              SuccessStateStatus() when state.entries.isEmpty => Text(
                l10n.eventRosterEmpty,
                style: context.kezinText.bodyMedium,
              ),
              SuccessStateStatus() => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.eventRosterCounts(
                      state.confirmedCount,
                      state.unconfirmedCount,
                    ),
                    style: context.kezinText.bodyMedium,
                  ),
                  for (final entry in state.entries)
                    KezinParticipantRow(
                      key: ValueKey(entry.participationId),
                      role: entry.confirmed
                          ? KezinParticipantRole.confirmed
                          : KezinParticipantRole.joined,
                      name: entry.name,
                      caption: entry.confirmed
                          ? l10n.eventRosterConfirmedCaption
                          : l10n.eventRosterUnconfirmedCaption,
                      avatar: entry.avatarUrl == null
                          ? null
                          : NetworkImage(entry.avatarUrl ?? ''),
                    ),
                  if (canRelease)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: KezinSpacing.spacing12,
                      ),
                      child: KezinButton(
                        label: l10n.eventReleaseAction,
                        type: KezinButtonType.outlined,
                        tone: KezinActionTone.destructive,
                        loading: state.releaseStatus.isLoading,
                        onPressed: state.releaseStatus.isLoading
                            ? null
                            : () => _release(context),
                      ),
                    ),
                ],
              ),
              _ => const KezinSkeleton(),
            },
          ],
        );
      },
    );
  }
}
