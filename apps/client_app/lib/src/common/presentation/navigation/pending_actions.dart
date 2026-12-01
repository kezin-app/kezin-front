import 'dart:async';

import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:shared/shared.dart';

/// Registers what each pending action of a guest runs once they signed in
/// and confirmed it (BRQ-01 S2, Story 101.7, D5). Epics 104-111 add theirs.
///
/// `create_event` (BRQ-01 A27, BRQ-04 A1) opens the event form through the
/// [CreateEventRouteContract]: the guest is signed in by then, so the form
/// opens empty or with the Draft of the device (Story 105.1).
void registerPendingActions(
  PendingActionRegistry registry,
  ClientRouteRegistry routes,
) {
  registry.register(
    PendingAction.createEventType,
    PendingActionHandler(
      label: (context) => context.l10n.pendingActionCreateEvent,
      run: (context, action) async =>
          routes.open(const CreateEventRouteContract()),
    ),
  );
}
