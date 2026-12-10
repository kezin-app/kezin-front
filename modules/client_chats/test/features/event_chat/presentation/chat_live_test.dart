import 'package:client_test_support/client_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chat_ui_support.dart';

const _member = ClientViewer.signedIn();

/// The chat while it is open: messages arriving in real time, the socket
/// dropping and coming back, the chat changing under the member (BRQ-09 S1
/// step 3, A2, A3, A7, A11, AC1, AC4, AC5; Story 109.2).
void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    group('live [${locale.languageCode}]', () {
      final l10n = l10nOf(locale);

      Future<void> open(
        WidgetTester tester, {
        void Function(FakeChatWorld world)? seed,
      }) => openChat(
        tester,
        viewer: _member,
        locale: locale,
        seed:
            seed ??
            (world) {
              world
                ..seedChat()
                ..addMessage('e-1', 'Already here');
            },
      );

      Future<void> pumpPast(WidgetTester tester, Duration time) async {
        await tester.pump(time);
        await settle(tester);
      }

      testWidgets('the chat subscribes to its socket when it opens', (
        tester,
      ) async {
        await open(tester);
        expect(chatSocket.isConnected, isTrue);
        expect(chatSocket.subscribedChats, {'chat-e-1'});
      });

      group('a message arrives (S1 step 3, AC1)', () {
        testWidgets("another member's message appears, newest at the bottom, "
            'and the read marker follows', (tester) async {
          await open(tester);
          final before = callsOf(FakeChatRemoteDataSource.updateReadMarkerOp);
          final message = chatWorld.incoming('e-1', 'Running late');
          await settle(tester);
          expect(find.text('Running late'), findsOneWidget);
          expect(
            tester.getTopLeft(find.text('Running late')).dy,
            greaterThan(tester.getTopLeft(find.text('Already here')).dy),
          );
          expect(
            callsOf(FakeChatRemoteDataSource.updateReadMarkerOp),
            before + 1,
          );
          expect(chatWorld.chat().lastReadMessageId, message.id);
        });

        testWidgets('the same message twice is shown once', (tester) async {
          await open(tester);
          final message = chatWorld.incoming('e-1', 'Running late');
          await settle(tester);
          chatSocket.push({
            'type': 'message_created',
            'chat_id': 'chat-e-1',
            'message': message.toJson('user-1'),
          });
          await settle(tester);
          expect(find.text('Running late'), findsOneWidget);
        });

        testWidgets("the organizer's message arrives with its label", (
          tester,
        ) async {
          await open(tester);
          chatWorld.incoming(
            'e-1',
            'Doors open',
            authorName: 'Dana',
            organizer: true,
          );
          await settle(tester);
          expect(find.text(l10n.chatOrganizerLabel), findsOneWidget);
        });

        testWidgets('a message with a link arrives with the warning', (
          tester,
        ) async {
          await open(tester);
          chatWorld.incoming('e-1', 'See https://example.org');
          await settle(tester);
          expect(find.text(l10n.chatLinkWarning), findsOneWidget);
        });

        testWidgets('a message of another chat is not shown', (tester) async {
          await open(tester);
          chatSocket.push({
            'type': 'message_created',
            'chat_id': 'chat-other',
            'message': {
              'message_id': 'x-1',
              'created_at': DateTime.utc(2026, 12, 2).toIso8601String(),
              'kind': 'user',
              'is_own': false,
              'author': {'user_id': 'u-5', 'display_name': 'Other'},
              'author_is_organizer': false,
              'text': 'Wrong chat',
              'contains_link': false,
            },
          });
          await settle(tester);
          expect(find.text('Wrong chat'), findsNothing);
        });

        testWidgets('an own message sent here is not doubled when the '
            'server pushes it back', (tester) async {
          await open(tester);
          await typeMessage(tester, 'From me');
          await tester.tap(sendButton(locale));
          await settle(tester);
          final stored = chatWorld.chat().messages.last;
          chatSocket.push({
            'type': 'message_created',
            'chat_id': 'chat-e-1',
            'message': stored.toJson('user-1'),
          });
          await settle(tester);
          expect(find.text('From me'), findsOneWidget);
        });

        testWidgets('into an empty chat: the empty state gives way', (
          tester,
        ) async {
          await open(tester, seed: (world) => world.seedChat());
          expect(find.text(l10n.chatEmptyTitle), findsOneWidget);
          chatWorld.incoming('e-1', 'First!');
          await settle(tester);
          expect(find.text(l10n.chatEmptyTitle), findsNothing);
          expect(find.text('First!'), findsOneWidget);
        });
      });

      group('moderation (A11, AC10)', () {
        testWidgets('a removed message shows "removed by moderator", not its '
            'text', (tester) async {
          await open(tester);
          final id = chatWorld.chat().messages.first.id;
          chatWorld.moderate('e-1', id);
          await settle(tester);
          expect(find.text(l10n.chatRemovedMessage), findsOneWidget);
          expect(find.text('Already here'), findsNothing);
        });

        testWidgets('a message hidden at triage is dropped for the member', (
          tester,
        ) async {
          await open(tester);
          final id = chatWorld.chat().messages.first.id;
          chatWorld.moderate('e-1', id, hidden: true);
          await settle(tester);
          expect(find.text('Already here'), findsNothing);
          expect(find.text(l10n.chatRemovedMessage), findsNothing);
        });
      });

      group('the chat changes under the member', () {
        testWidgets('it becomes read-only: the composer shows "Chat is '
            'closed" and sends nothing (R3, AC5)', (tester) async {
          await open(tester);
          await typeMessage(tester, 'Last word');
          chatWorld.changeState('e-1', readOnly: true);
          await settle(tester);
          expect(find.text(l10n.chatClosed), findsOneWidget);
          expect(find.text('Already here'), findsOneWidget);
          await tester.tap(sendButton(locale), warnIfMissed: false);
          await settle(tester);
          expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 0);
        });

        testWidgets('the member is removed: "Chat available to participants '
            'only", no messages, no composer (A2, AC4)', (tester) async {
          await open(tester);
          chatWorld.revokeMembership('e-1');
          // The bloc waits for the socket subscription to cancel, which
          // completes on the real microtask queue.
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          await settle(tester);
          expect(find.text(l10n.chatMembersOnlyTitle), findsOneWidget);
          expect(find.text('Already here'), findsNothing);
          expect(composer, findsNothing);
        });

        testWidgets('the account is restricted (close 4403): the chat stays '
            'and stops listening (A7)', (tester) async {
          await open(tester);
          chatSocket.closeWith(4403);
          await pumpPast(tester, const Duration(seconds: 5));
          expect(find.text('Already here'), findsOneWidget);
          expect(composer, findsOneWidget);
          expect(chatSocket.connects, 1, reason: 'no reconnect after 4403');
        });
      });

      group('connection lost and restored (Story 109.2)', () {
        testWidgets('a dropped socket reconnects and loads what was missed, '
            'without duplicates', (tester) async {
          await open(tester);
          chatSocket.drop();
          // A message arrives while the member is disconnected.
          chatWorld.addMessage('e-1', 'While you were away');
          await tester.pump(const Duration(milliseconds: 100));
          // The screen keeps working while the socket is down.
          expect(find.text('Already here'), findsOneWidget);
          expect(find.text('While you were away'), findsNothing);
          expect(composer, findsOneWidget);
          await pumpPast(tester, const Duration(seconds: 2));
          expect(chatSocket.connects, 2);
          expect(chatSocket.subscribedChats, {'chat-e-1'});
          expect(find.text('While you were away'), findsOneWidget);
          expect(find.text('Already here'), findsOneWidget);
        });

        testWidgets('no network: nothing arrives, then the missed messages '
            'load when the network is back', (tester) async {
          await open(tester);
          chatSocket.goOffline();
          await pumpPast(tester, const Duration(seconds: 5));
          chatWorld.addMessage('e-1', 'Sent in the tunnel');
          await pumpPast(tester, const Duration(seconds: 5));
          expect(find.text('Sent in the tunnel'), findsNothing);
          expect(composer, findsOneWidget);
          chatSocket.goOnline();
          await pumpPast(tester, const Duration(seconds: 2));
          expect(find.text('Sent in the tunnel'), findsOneWidget);
        });

        testWidgets('live messages keep coming after the reconnect', (
          tester,
        ) async {
          await open(tester);
          chatSocket.drop();
          await pumpPast(tester, const Duration(seconds: 2));
          chatWorld.incoming('e-1', 'Back again');
          await settle(tester);
          expect(find.text('Back again'), findsOneWidget);
        });
      });

      testWidgets('leaving the chat releases the socket without waiting for '
          'the next frame', (tester) async {
        await open(tester);
        expect(chatSocket.isConnected, isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        expect(chatSocket.isConnected, isFalse);
      });

      testWidgets('opening the chat moves the read marker to the latest '
          'message and clears its unread count (R8)', (tester) async {
        await open(
          tester,
          seed: (world) {
            world
              ..seedChat(unreadCount: 3)
              ..addMessages('e-1', 3);
          },
        );
        expect(callsOf(FakeChatRemoteDataSource.updateReadMarkerOp), 1);
        expect(
          chatWorld.chat().lastReadMessageId,
          chatWorld.chat().messages.last.id,
        );
        expect(chatWorld.chat().unreadCount, 0);
        expect(chatWorld.unreadTotal, 0);
      });
    });
  }
}
