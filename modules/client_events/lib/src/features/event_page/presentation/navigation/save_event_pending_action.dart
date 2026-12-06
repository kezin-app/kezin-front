import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/usecases/set_event_saved_use_case.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// The `save` pending action (BRQ-03 A5, BRQ-01 S2, AC4; Story 104.8): a guest
/// tapped Save on an event, signed in and confirmed "Continue with saving this
/// event?". It saves the event, then opens the event page, which shows it as
/// saved. A failure opens the page and is reported to the caller.
PendingActionHandler saveEventPendingAction() => PendingActionHandler(
  label: (context) => context.l10n.pendingSaveLabel,
  run: (context, action) async {
    final eventId = action.eventId;
    if (eventId == null) return;
    final result = await context.di<SetEventSavedUseCase>()(
      SetEventSavedParams(eventId, saved: true),
    );
    if (context.mounted) {
      unawaited(
        context.router.pushPath(ClientEventsPaths.eventPageOf(eventId)),
      );
    }
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) {
      throw StateError('The pending save failed: ${failure.runtimeType}');
    }
  },
);
