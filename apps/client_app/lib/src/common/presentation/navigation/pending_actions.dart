import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_events/client_events.dart';
import 'package:shared/shared.dart';

/// Registers what each pending action of a guest runs once they signed in
/// and confirmed it (BRQ-01 S2, Story 101.7, D5). Epics 104-111 add theirs.
///
/// `create_event` (BRQ-01 A27, BRQ-04 A1) opens the event form through the
/// the event form path: the guest is signed in by then, so the form
/// opens empty or with the Draft of the device (Story 105.1).
///
/// `open_chat` (BRQ-09 AC3) opens the chat of the event once the guest
/// signed in (Story 109.1).
///
/// `join` (BRQ-01 S2, A3, AC4, AC5) joins the event the guest chose and opens
/// its page (Story 104.2). `save` (BRQ-03 A5) saves the event and opens its
/// page (Story 104.8).
///
/// `join_private_link` (BRQ-07 S5, AC11) opens the private link the guest
/// came with and then the event page (Story 106.3).
void registerPendingActions(
  PendingActionRegistry registry,
  void Function(String path) openPath,
) {
  registry
    ..register(
      PendingAction.createEventType,
      PendingActionHandler(
        label: (context) => context.l10n.pendingActionCreateEvent,
        run: (context, action) async =>
            openPath(ClientEventsPaths.createEvent()),
      ),
    )
    ..register(PendingAction.joinEventType, joinEventPendingAction())
    ..register(PendingAction.saveEventType, saveEventPendingAction())
    ..register(
      PendingAction.openChatType,
      PendingActionHandler(
        label: (context) => context.l10n.pendingActionOpenChat,
        run: (context, action) async {
          final eventId = action.eventId;
          if (eventId != null) openPath(ClientChatsPaths.chatOf(eventId));
        },
      ),
    )
    ..register(
      PendingAction.joinPrivateLinkType,
      joinPrivateLinkPendingAction(),
    );
}
