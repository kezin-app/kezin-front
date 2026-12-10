import 'package:client_chats/client_chats.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/chat_ui_support.dart';

const _longName =
    'Aigerim Sadykova-Nurlanbekkyzy of the Almaty board games club';
const _longText =
    'Мы встречаемся у входа в семь часов вечера, пожалуйста, не опаздывайте, '
    'а если задерживаетесь, напишите сюда: Біз кешкі жеті сағатта кіреберісте '
    'кездесеміз, кешікпеңіздер, https://example.org/a/very/long/path/to/the/ '
    'meeting/point/in/the/old/town/of/Almaty';

/// No overflow or other Flutter exception on the narrow phone and at large
/// text, in en, ru and kk, with realistic long data.
void main() {
  Future<void> open(
    WidgetTester tester,
    ClientLayout layout,
    void Function(FakeChatWorld world) seed, {
    ClientViewer viewer = const ClientViewer.signedIn(),
    void Function()? arrange,
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    seed(chatWorld);
    arrange?.call();
    await layout.pump(
      tester,
      routes: clientChatsRoutes,
      path: ClientChatsPaths.chatOf('e-1'),
    );
    unmountChatOnTearDown(tester);
  }

  testClientLayouts('a busy chat with long names, texts and links', (
    tester,
    layout,
  ) async {
    await open(tester, layout, (world) {
      world
        ..seedChat(
          title: 'Board games night at the old town café',
          unreadCount: 2,
        )
        ..addMessage('e-1', _longText, authorName: _longName, organizer: true)
        ..addMessage('e-1', 'Ok', authorName: 'Dana')
        ..addOwnMessage('e-1', _longText)
        ..addMessage('e-1', 'Deleted', authorName: 'Deleted user')
        ..addSystemMessage('e-1', 'Event cancelled')
        ..addMessage('e-1', 'x' * 400, authorName: _longName);
      world.chat().messages[1].kind = 'removed_by_moderator';
    });
    chatWorld.incoming('e-1', _longText, authorName: _longName);
    await settle(tester);
  });

  testClientLayouts('the counter and a failed message with Retry', (
    tester,
    layout,
  ) async {
    await open(
      tester,
      layout,
      (world) => world.seedChat(),
      arrange: () => FakeCallControl.instance.failNextOffline(
        FakeChatRemoteDataSource.sendMessageOp,
      ),
    );
    await typeMessage(tester, _longText);
    await tester.tap(sendButton(layout.locale));
    await settle(tester);
    await typeMessage(tester, 'a' * 2001);
  });

  testClientLayouts('the closed notice and the blocked-organizer banner', (
    tester,
    layout,
  ) async {
    await open(tester, layout, (world) {
      world
        ..seedChat(phase: FakeChatPhase.closed, organizerBlocked: true)
        ..addMessage('e-1', _longText, authorName: _longName);
    });
  });

  testClientLayouts('the restriction notice and the rate-limit pause', (
    tester,
    layout,
  ) async {
    await open(
      tester,
      layout,
      (world) => world.seedChat(),
      viewer: ClientViewer.suspended(
        blockedUntil: DateTime.now().add(const Duration(days: 9)),
      ),
    );
    await typeMessage(tester, 'Let me in');
    await tester.tap(sendButton(layout.locale));
    await settle(tester);
  });

  testClientLayouts('the empty chat', (tester, layout) async {
    await open(tester, layout, (world) => world.seedChat());
  });

  testClientLayouts('the load error', (tester, layout) async {
    await open(
      tester,
      layout,
      (world) => world.seedChat(),
      arrange: () => FakeCallControl.instance.failNext(
        FakeChatRemoteDataSource.getByEventOp,
      ),
    );
  });

  testClientLayouts('the members-only state', (tester, layout) async {
    await open(
      tester,
      layout,
      (world) => world.seedChat(relation: FakeChatRelation.waitlisted),
    );
  });

  testClientLayouts('the message actions menu', (tester, layout) async {
    await open(tester, layout, (world) {
      world
        ..seedChat()
        ..addMessage('e-1', 'Where do we meet?', authorName: _longName);
    });
    await longPressMessage(tester, 'Where do we meet?');
  });
}
