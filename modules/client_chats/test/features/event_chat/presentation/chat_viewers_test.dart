import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chat_ui_support.dart';

/// Who looks at the chat of an event (BRQ-09 4.2, A1, A2, A7, AC2-AC4).
enum _Viewer {
  organizer(ClientViewer.signedIn(), FakeChatRelation.organizer),
  going(ClientViewer.signedIn(), FakeChatRelation.going),
  pending(ClientViewer.signedIn(), FakeChatRelation.pending),
  waitlisted(ClientViewer.signedIn(), FakeChatRelation.waitlisted),
  removed(ClientViewer.signedIn(), FakeChatRelation.removed),
  notAMember(ClientViewer.signedIn(), FakeChatRelation.none),
  guest(ClientViewer.guest, FakeChatRelation.none);

  const _Viewer(this.viewer, this.relation);

  final ClientViewer viewer;
  final FakeChatRelation relation;
}

const _members = {_Viewer.organizer, _Viewer.going};
const _refused = {
  _Viewer.pending,
  _Viewer.waitlisted,
  _Viewer.removed,
  _Viewer.notAMember,
};

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    group('viewers [${locale.languageCode}]', () {
      final l10n = l10nOf(locale);

      List<ShownWhen<_Viewer>> matrix() => [
        ShownWhen(
          'a message of the chat',
          brq: 'BRQ-09 S1 step 1, 4.2',
          when: _members,
          finder: () => find.text('See you at 7'),
        ),
        ShownWhen(
          'the message composer',
          brq: 'BRQ-09 S1 step 2, 4.2',
          when: _members,
          finder: () => composer,
        ),
        ShownWhen(
          'the send button',
          brq: 'BRQ-09 S1 step 2',
          when: _members,
          finder: () => sendButton(locale),
        ),
        ShownWhen(
          'the "Organizer" label on the organizer\'s message',
          brq: 'BRQ-09 4.2',
          when: _members,
          finder: () => find.text(l10n.chatOrganizerLabel),
        ),
        ShownWhen(
          '"Chat available to participants only"',
          brq: 'BRQ-09 A1, A2, AC2, AC4',
          when: _refused,
          finder: () => find.text(l10n.chatMembersOnlyTitle),
        ),
        ShownWhen(
          'the load error for a guest, who has no access',
          brq: 'BRQ-09 4.2, AC3 (the sign-in wall is the app guard)',
          when: const {_Viewer.guest},
          finder: () => find.text(l10n.chatLoadFailedTitle),
        ),
      ];

      for (final who in _Viewer.values) {
        testWidgets(who.name, (tester) async {
          await openChat(
            tester,
            viewer: who.viewer,
            locale: locale,
            seed: (world) {
              world
                ..seedChat(relation: who.relation)
                ..addMessage(
                  'e-1',
                  'See you at 7',
                  authorId: 'user-9',
                  authorName: 'Dana',
                  organizer: true,
                );
            },
          );
          expectShownWhen(matrix(), who);
          if (who != _Viewer.guest && !_members.contains(who)) {
            // A refused viewer never gets a message: the fake server sent
            // none, and the screen shows no message and no composer.
            expect(bubbles, findsNothing);
          }
        });
      }

      testWidgets('a member opening the chat reads, in order, newest last', (
        tester,
      ) async {
        await openChat(
          tester,
          viewer: const ClientViewer.signedIn(),
          locale: locale,
          seed: (world) {
            world
              ..seedChat()
              ..addMessages('e-1', 3);
          },
        );
        final ys = [
          for (var i = 1; i <= 3; i++)
            tester.getTopLeft(find.text('Message $i')).dy,
        ];
        expect(ys[0], lessThan(ys[1]));
        expect(ys[1], lessThan(ys[2]));
      });

      testWidgets('a guest reaches no message, no composer and sends nothing', (
        tester,
      ) async {
        await openChat(
          tester,
          viewer: ClientViewer.guest,
          locale: locale,
          seed: (world) {
            world
              ..seedChat()
              ..addMessage('e-1', 'Members only');
          },
        );
        expect(find.text('Members only'), findsNothing);
        expect(bubbles, findsNothing);
        expect(composer, findsNothing);
        expect(callsOf(FakeChatRemoteDataSource.listMessagesOp), 0);
        expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 0);
        expect(chatSocket.connects, 0, reason: 'no socket for a guest');
      });

      testWidgets('a refused viewer sends no request for messages', (
        tester,
      ) async {
        await openChat(
          tester,
          viewer: const ClientViewer.signedIn(),
          locale: locale,
          seed: (world) =>
              world.seedChat(relation: FakeChatRelation.waitlisted),
        );
        expect(callsOf(FakeChatRemoteDataSource.listMessagesOp), 0);
        expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 0);
        expect(find.byType(KezinStateView), findsOneWidget);
      });
    });
  }
}
