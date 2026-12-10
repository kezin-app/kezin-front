import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/waitlist_entry.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/join_request_closed_failure.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/waitlist_event_full_failure.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/waitlist/waitlist_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The waitlist in promotion order (BRQ-05 S3, A5, R4): the Organizer can
/// move one person into a free seat out of turn (R2, R5). Needs a
/// [WaitlistBloc] above it.
class WaitlistSection extends StatelessWidget {
  const WaitlistSection({super.key});

  Future<void> _promote(BuildContext context, WaitlistEntry entry) async {
    final l10n = context.l10n;
    final bloc = context.read<WaitlistBloc>();
    final confirmed = await KezinAlert.show<bool>(
      context,
      title: l10n.eventWaitlistPromoteTitle(entry.name),
      description: l10n.eventWaitlistPromoteDescription,
      primaryAction: KezinOverlayAction(
        label: l10n.eventWaitlistPromote,
        value: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: l10n.eventReleaseCancel,
        value: false,
      ),
    );
    if (confirmed ?? false) bloc.add(WaitlistEvent.promoted(entry));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<WaitlistBloc, WaitlistState>(
      listenWhen: (previous, current) =>
          previous.promoteStatus != current.promoteStatus,
      listener: (context, state) {
        final status = state.promoteStatus;
        if (status is SuccessStateStatus) {
          KezinSnackbar.show(
            context,
            message: l10n.eventWaitlistPromoted(state.promotedName ?? ''),
            tone: KezinSnackbarTone.success,
          );
        } else if (status is ErrorStateStatus) {
          KezinSnackbar.show(
            context,
            message: switch (status.failure) {
              WaitlistEventFullFailure() => l10n.eventWaitlistFull,
              JoinRequestClosedFailure() => l10n.eventWaitlistClosed,
              final failure => failure.messageTextOrDefault(context),
            },
            tone: KezinSnackbarTone.error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<WaitlistBloc>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing8,
          children: [
            Text(
              l10n.eventWaitlistTitle,
              style: context.kezinTextEmphasized.titleMedium,
            ),
            switch (state.status) {
              ErrorStateStatus() => KezinCallout(
                title: l10n.eventRosterLoadError,
                primaryActionLabel: l10n.eventRosterRetry,
                onPrimaryAction: () => bloc.add(const WaitlistEvent.started()),
              ),
              SuccessStateStatus() when state.entries.isEmpty => Text(
                l10n.eventWaitlistEmpty,
                style: context.kezinText.bodyMedium,
              ),
              SuccessStateStatus() => Column(
                children: [
                  for (final entry in state.entries)
                    KezinParticipantRow(
                      key: ValueKey(entry.entryId),
                      role: KezinParticipantRole.waitlisted,
                      name: entry.name,
                      position: entry.position,
                      avatar: resolveMediaImage(entry.avatarUrl),
                      moreLoading: state.promotingEntryId == entry.entryId,
                      // The promoted person keeps More (it shows the loading
                      // state and ignores taps); the others lose it meanwhile.
                      onMore:
                          state.promoteStatus.isLoading &&
                              state.promotingEntryId != entry.entryId
                          ? null
                          : () => _promote(context, entry),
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
