import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_organizer/domain/entities/join_request_outcome.dart';
import 'package:client_events/src/features/event_organizer/domain/failures/join_request_closed_failure.dart';
import 'package:client_events/src/features/event_organizer/presentation/blocs/join_requests/join_requests_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The pending join requests of an Approval event (BRQ-05 S2 step 2): each
/// row with Decline and Approve; a decided row leaves the list. Needs a
/// [JoinRequestsBloc] above it. Failures and results show as a snackbar.
class JoinRequestsSection extends StatelessWidget {
  const JoinRequestsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<JoinRequestsBloc, JoinRequestsState>(
      listenWhen: (previous, current) =>
          previous.notice != current.notice ||
          previous.failure != current.failure,
      listener: (context, state) {
        final notice = state.notice;
        final failure = state.failure;
        if (failure != null) {
          KezinSnackbar.show(
            context,
            message: failure is JoinRequestClosedFailure
                ? l10n.eventRequestsClosed
                : failure.messageTextOrDefault(context),
            tone: KezinSnackbarTone.error,
          );
        } else if (notice != null) {
          final name = notice.request.name;
          KezinSnackbar.show(
            context,
            message: switch (notice.decision.outcome) {
              JoinRequestOutcome.waitlisted =>
                l10n.eventRequestsApprovedWaitlist(name),
              JoinRequestOutcome.declined => l10n.eventRequestsDeclined(name),
              JoinRequestOutcome.going => l10n.eventRequestsApproved(name),
            },
            tone: KezinSnackbarTone.success,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<JoinRequestsBloc>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing8,
          children: [
            Text(
              l10n.eventRequestsTitle,
              style: context.kezinTextEmphasized.titleMedium,
            ),
            switch (state.status) {
              ErrorStateStatus() => KezinCallout(
                title: l10n.eventRequestsLoadError,
                primaryActionLabel: l10n.eventRequestsRetry,
                onPrimaryAction: () =>
                    bloc.add(const JoinRequestsEvent.started()),
              ),
              SuccessStateStatus() when state.requests.isEmpty => Text(
                l10n.eventRequestsEmpty,
                style: context.kezinText.bodyMedium,
              ),
              SuccessStateStatus() => Column(
                children: [
                  for (final request in state.requests)
                    KezinParticipantRow(
                      key: ValueKey(request.participationId),
                      role: KezinParticipantRole.request,
                      name: request.name,
                      avatar: resolveMediaImage(request.avatarUrl),
                      declineLabel: l10n.eventRequestsDecline,
                      approveLabel: l10n.eventRequestsApprove,
                      // The pressed button shows the loading state (it
                      // ignores taps meanwhile); the other one is disabled.
                      declineLoading:
                          state.deciding[request.participationId] == false,
                      approveLoading:
                          state.deciding[request.participationId] ?? false,
                      onDecline:
                          state.deciding[request.participationId] ?? false
                          ? null
                          : () => bloc.add(
                              JoinRequestsEvent.decided(
                                request: request,
                                approve: false,
                              ),
                            ),
                      onApprove:
                          state.deciding[request.participationId] == false
                          ? null
                          : () => bloc.add(
                              JoinRequestsEvent.decided(
                                request: request,
                                approve: true,
                              ),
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
