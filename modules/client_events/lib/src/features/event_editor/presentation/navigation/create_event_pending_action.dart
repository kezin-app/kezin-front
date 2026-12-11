import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:shared/shared.dart';

/// The `create_event` pending action (BRQ-01 A27, BRQ-04 A1; Story 101.7): a
/// guest tapped Create, signed in and confirmed "Continue with creating an
/// event?". It opens the event form by its path. The guest is signed in by
/// then, so the form opens empty or with the Draft of the device (Story
/// 105.1).
PendingActionHandler createEventPendingAction() => PendingActionHandler(
  label: (context) => context.l10n.pendingActionCreateEvent,
  run: (context, action) async =>
      unawaited(context.router.pushPath(ClientEventsPaths.createEvent())),
);
