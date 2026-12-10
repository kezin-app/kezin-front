import 'package:client_chats/client_chats.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;
import 'package:shared/shared.dart';

/// The localizations of [locale] for finding texts without hard-coding them.
ClientChatsLocalizations l10nOf(Locale locale) =>
    lookupClientChatsLocalizations(locale);

/// The localizations of the shared widgets (send button, delivery marks).
SharedLocalizations sharedL10nOf(Locale locale) =>
    lookupSharedLocalizations(locale);

/// The fake server's chats.
FakeChatWorld get chatWorld => sl<FakeChatWorld>();

/// The server side of the chat socket.
FakeChatSocket get chatSocket => sl<FakeChatSocket>();

/// The calls that reached the fake of [operation].
int callsOf(String operation) => FakeCallControl.instance.calls(operation);

/// Opens the chat of event [eventId] on the real route for [viewer], with
/// the world seeded by [seed] first (a chat of the viewer as a joined member
/// of an upcoming event by default) and [arrange] run before the screen
/// opens (to queue a failure or hold a call).
Future<ClientTestRouter> openChat(
  WidgetTester tester, {
  required ClientViewer viewer,
  void Function(FakeChatWorld world)? seed,
  void Function()? arrange,
  String eventId = 'e-1',
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  (seed ?? (world) => world.seedChat())(chatWorld);
  arrange?.call();
  final shell = await pumpClientRoutes(
    tester,
    routes: clientChatsRoutes,
    path: ClientChatsPaths.chatOf(eventId),
    locale: locale,
    size: size,
    textScale: textScale,
  );
  // The chat socket keeps a heartbeat timer until the screen has left and
  // the gateway closed it: leave the screen first.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
  return shell;
}

/// A Snackbar on the screen.
Finder get snackbar => find.byType(SnackBar);

/// The composer.
Finder get composer => find.byType(KezinMessageComposer);

/// The text input of the composer.
Finder get composerInput =>
    find.descendant(of: composer, matching: find.byType(EditableText));

/// The send button of the composer.
Finder sendButton(Locale locale) => find.byWidgetPredicate(
  (widget) =>
      widget is KezinIconButton &&
      widget.semanticLabel == sharedL10nOf(locale).messageSend,
  description: 'the send button',
);

/// Every bubble of the list.
Finder get bubbles => find.byType(KezinMessageBubble);

/// The state view of the whole screen.
Finder get stateView => find.byType(KezinStateView);

/// Types [text] into the composer.
Future<void> typeMessage(WidgetTester tester, String text) async {
  await tester.enterText(composerInput, text);
  await tester.pump();
}

/// Lets the answers reach the screen.
Future<void> settle(WidgetTester tester) => settleClient(tester);

/// The bubble that holds [text].
Finder bubbleWith(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byType(KezinMessageBubble),
);

/// Opens the actions of the message [text] by a long press, as a member does.
Future<void> longPressMessage(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pump();
  await tester.longPress(find.text(text));
  await settle(tester);
}

/// The menu row labelled [label].
Finder menuRow(String label) => find.descendant(
  of: find.byType(KezinMenu),
  matching: find.text(label),
);

/// The button of the design system labelled [label].
Finder buttonLabelled(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.label == label,
  description: 'KezinButton "$label"',
);

/// The outgoing bubbles in the delivery state [delivery].
Finder deliveredBubbles(KezinMessageDelivery delivery) =>
    find.byWidgetPredicate(
      (widget) =>
          widget is KezinMessageBubble &&
          widget.direction == KezinMessageDirection.outgoing &&
          widget.delivery == delivery,
      description: 'outgoing bubbles in state ${delivery.name}',
    );

/// Opens the chat again on the same fake world (after the screen was left).
Future<ClientTestRouter> reopenChat(
  WidgetTester tester, {
  String eventId = 'e-1',
  Locale locale = const Locale('en'),
}) async {
  final shell = await pumpClientRoutes(
    tester,
    routes: clientChatsRoutes,
    path: ClientChatsPaths.chatOf(eventId),
    locale: locale,
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
  return shell;
}

/// Leaves the screen when the test ends, so the chat socket closes before
/// the framework checks for pending timers.
void unmountChatOnTearDown(WidgetTester tester) => addTearDown(() async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
});
