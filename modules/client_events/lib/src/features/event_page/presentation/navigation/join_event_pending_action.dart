import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_waitlist_use_case.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The `join` pending action (BRQ-01 S2, A3, AC4, AC5; Stories 101.7 and
/// 104.2): a guest tapped Join on an event page, signed in and confirmed
/// "Continue with joining this event?". It joins the event, then opens the
/// event page, which shows the new state ("You are going", "Request sent").
///
/// - An event that filled up meanwhile takes no seat: the person is offered
///   the waitlist and the page opens (BRQ-01 A3, AC5).
/// - A refusal (restriction, not joinable, a missing private-event right)
///   opens the page, which shows the state; a person who backed out of the
///   phone or acknowledgment step ends on the page too.
/// - A failure that never reached the server opens the page and is reported
///   to the caller, which shows its error Snackbar.
PendingActionHandler joinEventPendingAction() => PendingActionHandler(
  label: (context) => context.l10n.pendingJoinLabel,
  run: (context, action) async {
    final eventId = action.eventId;
    if (eventId == null) return;
    final gate = context.read<BeforeFirstJoinGate>();
    final joinEvent = context.di<JoinEventUseCase>();
    final joinWaitlist = context.di<JoinWaitlistUseCase>();
    final result = await joinEvent(
      JoinEventParams(eventId: eventId, gate: gate),
    );
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure is ParticipationFailure &&
        failure.reason == ParticipationFailureReason.eventFull &&
        context.mounted) {
      final l10n = context.l10n;
      final confirmed = await KezinAlert.show<bool>(
        context,
        title: l10n.pendingJoinFullTitle,
        primaryAction: KezinOverlayAction<bool>(
          label: l10n.pendingJoinFullConfirm,
          value: true,
        ),
        secondaryAction: KezinOverlayAction<bool>(
          label: l10n.pendingJoinFullCancel,
          value: false,
        ),
      );
      if (confirmed ?? false) {
        await joinWaitlist(JoinEventParams(eventId: eventId, gate: gate));
      }
    }
    if (context.mounted) {
      unawaited(
        context.router.pushPath(ClientEventsPaths.eventPageOf(eventId)),
      );
    }
    if (failure != null && failure is! ParticipationFailure) {
      throw StateError('The pending join failed: ${failure.runtimeType}');
    }
  },
);
