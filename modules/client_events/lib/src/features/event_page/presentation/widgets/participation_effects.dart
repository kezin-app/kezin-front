import 'dart:async';

import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/received_invitation/received_invitation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/extensions/participation_failure_text_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The effects of the viewer's actions on the event page, as listeners above
/// [child]: the viewer's own participation is read when a signed-in viewer's
/// page has loaded; a refusal or failure shows a Snackbar (with "Retry" when
/// the action never reached the server, BRQ-05 A12); the private gender is
/// asked once when the server needs it (Q-GENDER); and every change reloads
/// the page, so counts and seats follow.
class ParticipationEffects extends StatelessWidget {
  const ParticipationEffects({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<EventPageBloc, EventPageState>(
        listenWhen: (previous, current) =>
            previous.event == null && current.event?.viewer != null,
        listener: (context, state) {
          context.read<ParticipationBloc>().add(
            const ParticipationEvent.loaded(),
          );
          // An invitation to this event, if the viewer has one (Story 106.5).
          context.read<ReceivedInvitationBloc>().add(
            const ReceivedInvitationEvent.loaded(),
          );
        },
      ),
      BlocListener<ParticipationBloc, ParticipationState>(
        listenWhen: (previous, current) =>
            previous.failureSerial != current.failureSerial,
        listener: _onFailure,
      ),
      BlocListener<ParticipationBloc, ParticipationState>(
        listenWhen: (previous, current) =>
            previous.genderRequests != current.genderRequests,
        listener: (context, state) => unawaited(_askGender(context)),
      ),
      BlocListener<ParticipationBloc, ParticipationState>(
        listenWhen: (previous, current) =>
            previous.confirmPrompts != current.confirmPrompts,
        listener: (context, state) => unawaited(_askConfirmation(context)),
      ),
      BlocListener<ParticipationBloc, ParticipationState>(
        listenWhen: (previous, current) => previous.changes != current.changes,
        listener: (context, state) {
          context.read<EventPageBloc>().add(const EventPageEvent.refreshed());
          // The state moved on (a request decided, a seat gone): the own
          // participation is read again too, or it would keep the old state.
          final failure = state.failure;
          if (failure is ParticipationFailure &&
              failure.reason == ParticipationFailureReason.stateChanged) {
            context.read<ParticipationBloc>().add(
              const ParticipationEvent.loaded(),
            );
          }
        },
      ),
    ],
    child: child,
  );

  void _onFailure(BuildContext context, ParticipationState state) {
    final failure = state.failure;
    if (failure == null) return;
    final bloc = context.read<ParticipationBloc>();
    final retry = failure.isRetryable
        ? _retryEvent(state.failedAction, state)
        : null;
    KezinSnackbar.show(
      context,
      message: failure.participationMessage(context),
      actionLabel: retry == null ? null : context.l10n.eventActionRetry,
      onAction: retry == null ? null : () => bloc.add(retry),
    );
  }

  ParticipationEvent? _retryEvent(
    ParticipationAction? action,
    ParticipationState state,
  ) => switch (action) {
    ParticipationAction.join => ParticipationEvent.joinPressed(
      categoryId: state.categoryId,
      eventType: state.eventType,
    ),
    ParticipationAction.joinWaitlist =>
      const ParticipationEvent.waitlistJoinPressed(),
    ParticipationAction.cancelRequest =>
      const ParticipationEvent.requestCancelled(),
    ParticipationAction.leaveWaitlist =>
      const ParticipationEvent.waitlistLeft(),
    ParticipationAction.leave => const ParticipationEvent.left(),
    ParticipationAction.confirm => const ParticipationEvent.confirmed(),
    null => null,
  };

  /// The event starts within 24 h: confirm right after the join (BRQ-05 A9).
  Future<void> _askConfirmation(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<ParticipationBloc>();
    final confirmed = await KezinAlert.show<bool>(
      context,
      title: l10n.eventActionConfirmPromptTitle,
      description: l10n.eventActionConfirmPromptDescription,
      primaryAction: KezinOverlayAction<bool>(
        label: l10n.eventActionConfirm,
        value: true,
      ),
      secondaryAction: KezinOverlayAction<bool>(
        label: l10n.eventActionConfirmLater,
        value: false,
      ),
    );
    if (confirmed ?? false) bloc.add(const ParticipationEvent.confirmed());
  }

  Future<void> _askGender(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<ParticipationBloc>();
    final gender = await KezinAlert.show<UserGender>(
      context,
      title: l10n.eventActionGenderTitle,
      description: l10n.eventActionGenderDescription,
      primaryAction: KezinOverlayAction<UserGender>(
        label: l10n.eventActionGenderFemale,
        value: UserGender.female,
      ),
      secondaryAction: KezinOverlayAction<UserGender>(
        label: l10n.eventActionGenderMale,
        value: UserGender.male,
      ),
    );
    if (gender == null) return;
    bloc.add(ParticipationEvent.genderChosen(gender));
  }
}
