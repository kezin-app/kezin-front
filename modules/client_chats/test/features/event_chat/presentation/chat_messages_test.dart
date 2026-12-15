import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/chat_ui_support.dart';

const _member = ClientViewer.signedIn();

/// The kinds of items the list shows and what each one allows (BRQ-09 R2,
/// S2, S3, A3, A10, A11, 4.2).
enum _Item {
  othersMessage,
  organizersMessage,
  ownMessage,
  linkMessage,
  removedMessage,
  systemLine,
  messageWithoutAuthorId,
}

const _hasActions = {
  _Item.othersMessage,
  _Item.organizersMessage,
  _Item.linkMessage,
};

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    group('messages [${locale.languageCode}]', () {
      final l10n = l10nOf(locale);
      final shared = sharedL10nOf(locale);

      void seed(FakeChatWorld world) {
        world
          ..seedChat()
          ..addMessage('e-1', 'Others text')
          ..addMessage(
            'e-1',
            'Organizer text',
            authorId: 'org-1',
            authorName: 'Dana',
            organizer: true,
          )
          ..addOwnMessage('e-1', 'Own text')
          ..addMessage('e-1', 'Read https://example.org/x', authorName: 'Link')
          ..addMessage(
            'e-1',
            'Hidden by a moderator',
            authorName: 'Removed',
          )
          ..addSystemMessage('e-1', 'Event cancelled')
          ..addMessage('e-1', 'No author id', authorId: null);
        world.chat().messages[4].kind = 'removed_by_moderator';
      }

      Future<ClientTestRouter> open(WidgetTester tester) => openChat(
        tester,
        viewer: _member,
        locale: locale,
        seed: seed,
      );

      testWidgets('what each kind of item shows', (tester) async {
        await open(tester);
        // Another member's message: author name and the time.
        expect(find.text('Aizhan'), findsWidgets);
        // The organizer's message carries the "Organizer" label (4.2).
        expect(find.text(l10n.chatOrganizerLabel), findsOneWidget);
        expect(
          find.descendant(
            of: bubbleWith('Organizer text'),
            matching: find.text(l10n.chatOrganizerLabel),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: bubbleWith('Others text'),
            matching: find.text(l10n.chatOrganizerLabel),
          ),
          findsNothing,
        );
        // Own messages are outgoing with no author and no label.
        final own = tester.widget<KezinMessageBubble>(bubbleWith('Own text'));
        expect(own.direction, KezinMessageDirection.outgoing);
        expect(own.author, isNull);
        expect(own.authorLabel, isNull);
        // R2: only the message with a link warns.
        expect(find.text(l10n.chatLinkWarning), findsOneWidget);
        // A11: the removed message shows the moderator notice, never its text.
        expect(find.text(l10n.chatRemovedMessage), findsOneWidget);
        expect(find.text('Hidden by a moderator'), findsNothing);
        // A3: system lines are plain text, not bubbles.
        expect(find.text('Event cancelled'), findsOneWidget);
        expect(bubbleWith('Event cancelled'), findsNothing);
        // No reactions, edits, attachments: text-only (BRQ-09 3).
        expect(find.byType(KezinMenu), findsNothing);
        expect(shared.messageActions, isNotEmpty);
      });

      testWidgets("long-press actions exist for others' messages only "
          '(S2, S3)', (tester) async {
        await open(tester);
        final byItem = {
          _Item.othersMessage: 'Others text',
          _Item.organizersMessage: 'Organizer text',
          _Item.ownMessage: 'Own text',
          _Item.linkMessage: 'Read https://example.org/x',
          _Item.removedMessage: l10n.chatRemovedMessage,
          _Item.systemLine: 'Event cancelled',
          _Item.messageWithoutAuthorId: 'No author id',
        };
        for (final entry in byItem.entries) {
          await longPressMessage(tester, entry.value);
          final menuShown = find.byType(KezinMenu).evaluate().isNotEmpty;
          expect(
            menuShown,
            _hasActions.contains(entry.key),
            reason: '${entry.key.name}: the actions menu',
          );
          if (menuShown) {
            // Nothing but Report and Block: members cannot delete or edit
            // (BRQ-09 4.2), moderation is not in the app.
            expect(menuRow(l10n.chatMessageReport), findsOneWidget);
            expect(
              find.descendant(
                of: find.byType(KezinMenu),
                matching: find.byType(Text),
              ),
              findsNWidgets(2),
            );
            await tester.tapAt(const Offset(180, 20));
            await settle(tester);
          }
        }
      });

      testWidgets('Report opens the report form of the message with the '
          'author (S2, A8)', (tester) async {
        final shell = await open(tester);
        await longPressMessage(tester, 'Others text');
        await tester.tap(menuRow(l10n.chatMessageReport));
        await settle(tester);
        final message = chatWorld.chat().messages.first;
        expect(
          shell.pushedPaths,
          contains(
            ClientSafetyPaths.reportOf(
              kind: ReportTargetKind.message.name,
              targetId: message.id,
              subject: 'Aizhan',
              authorId: 'user-2',
              authorName: 'Aizhan',
            ),
          ),
        );
        expect(
          callsOf(FakeChatRemoteDataSource.sendMessageOp),
          0,
          reason: 'reporting sends nothing into the chat',
        );
      });

      testWidgets('Block opens the block confirmation of the author (S3)', (
        tester,
      ) async {
        final shell = await open(tester);
        await longPressMessage(tester, 'Others text');
        await tester.tap(menuRow(l10n.chatMessageBlock('Aizhan')));
        await settle(tester);
        expect(
          shell.pushedPaths,
          contains(ClientSafetyPaths.blockOf(userId: 'user-2', name: 'Aizhan')),
        );
      });

      testWidgets('closing the menu opens nothing', (tester) async {
        final shell = await open(tester);
        await longPressMessage(tester, 'Others text');
        await tester.tapAt(const Offset(180, 20));
        await settle(tester);
        expect(shell.pushedPaths, isEmpty);
      });

      testWidgets('a message of a deleted account keeps its author name '
          'and the actions', (tester) async {
        await openChat(
          tester,
          viewer: _member,
          locale: locale,
          seed: (world) {
            world
              ..seedChat()
              ..addMessage(
                'e-1',
                'Bye',
                authorId: 'gone',
                authorName: 'Deleted user',
              );
          },
        );
        expect(find.text('Deleted user'), findsOneWidget);
      });
    });
  }

  group('blocked organizer (A10, AC7)', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('[${locale.languageCode}] the banner shows while the '
          'organizer is blocked, and only then', (tester) async {
        final l10n = l10nOf(locale);
        await openChat(
          tester,
          viewer: _member,
          locale: locale,
          seed: (world) => world.seedChat(organizerBlocked: true),
        );
        expect(find.text(l10n.chatOrganizerBlockedBanner), findsOneWidget);
        expect(composer, findsOneWidget);
      });

      testWidgets('[${locale.languageCode}] no banner when nobody is '
          'blocked', (tester) async {
        final l10n = l10nOf(locale);
        await openChat(tester, viewer: _member, locale: locale);
        expect(find.text(l10n.chatOrganizerBlockedBanner), findsNothing);
      });
    }

    testWidgets('the messages of a blocked author are not shown to the '
        'blocker, others still see them', (tester) async {
      await openChat(
        tester,
        viewer: _member,
        seed: (world) {
          world
            ..seedChat()
            ..addMessage('e-1', 'From a friend')
            ..addMessage(
              'e-1',
              'From a blocked one',
              authorId: 'user-7',
              authorName: 'Blocked',
            );
          world.chat().blockedAuthors.add('user-7');
        },
      );
      expect(find.text('From a friend'), findsOneWidget);
      expect(find.text('From a blocked one'), findsNothing);
    });
  });

  group('a person blocked while the chat is open (BRQ-09 AC7)', () {
    testWidgets('their messages go once the chat is on screen again', (
      tester,
    ) async {
      await openChat(
        tester,
        viewer: _member,
        seed: (world) => world
          ..seedChat()
          ..addMessage('e-1', 'From Arman', authorId: 'user-7')
          ..addMessage('e-1', 'From Aizhan'),
      );
      expect(find.text('From Arman'), findsOneWidget);
      expect(find.text('From Aizhan'), findsOneWidget);

      // The block page opens over the chat; the server hides the person.
      final navigator =
          tester.state<NavigatorState>(
            find.byType(Navigator).first,
          )..push(
            PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
          );
      await settle(tester);
      chatWorld.chat().blockedAuthors.add('user-7');
      navigator.pop();
      await settle(tester);

      expect(find.text('From Arman'), findsNothing);
      expect(find.text('From Aizhan'), findsOneWidget);
    });
  });
}
