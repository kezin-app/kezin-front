import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_chats/src/common/presentation/extensions/client_chats_context_x.dart';
import 'package:shared/shared.dart';

/// The `open_chat` pending action (BRQ-09 AC3; Story 109.1): a guest tapped
/// the chat of an event, signed in and confirmed "Continue with opening the
/// chat?". It opens the chat of the event by its path; an action without an
/// event does nothing.
PendingActionHandler openChatPendingAction() => PendingActionHandler(
  label: (context) => context.l10n.pendingActionOpenChat,
  run: (context, action) async {
    final eventId = action.eventId;
    if (eventId == null) return;
    unawaited(context.router.pushPath(ClientChatsPaths.chatOf(eventId)));
  },
);
