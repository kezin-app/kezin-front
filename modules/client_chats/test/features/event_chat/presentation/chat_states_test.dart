import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chat_ui_support.dart';

const _member = ClientViewer.signedIn();

/// The states of the chat screen: first load, empty, errors with Retry,
/// offline, and history in pages of 50 (BRQ-09 S1 steps 1 and 4, A1).
void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    group('states [${locale.languageCode}]', () {
      final l10n = l10nOf(locale);

      FakeChatRemoteDataSource server() => sl<FakeChatRemoteDataSource>();

      /// The pages of older messages asked so far (not the latest page, not
      /// the catch-up of the live connection).
      int olderPages() =>
          server().listRequests.where((r) => r.before != null).length;

      Future<void> scrollUpTo(WidgetTester tester, String text) async {
        for (var i = 0; i < 60 && find.text(text).evaluate().isEmpty; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, 700));
          await settle(tester);
        }
      }

      group('first load', () {
        testWidgets('a spinner while the chat loads, no composer, no '
            'messages', (tester) async {
          await openChat(
            tester,
            viewer: _member,
            locale: locale,
            seed: (world) {
              world
                ..seedChat()
                ..addMessage('e-1', 'Already here');
            },
            arrange: () => FakeCallControl.instance.hold(
              FakeChatRemoteDataSource.getByEventOp,
            ),
          );
          expect(
            find.byWidgetPredicate(
              (w) => w is KezinProgress && w.type == KezinProgressType.circular,
            ),
            findsOneWidget,
          );
          expect(composer, findsNothing);
          expect(find.text('Already here'), findsNothing);
          expect(stateView, findsNothing);
          FakeCallControl.instance.release(
            FakeChatRemoteDataSource.getByEventOp,
          );
          await settle(tester);
          expect(find.text('Already here'), findsOneWidget);
          expect(composer, findsOneWidget);
        });

        testWidgets('the chat title is the event title once loaded', (
          tester,
        ) async {
          await openChat(tester, viewer: _member, locale: locale);
          expect(find.text('Board games night'), findsOneWidget);
        });
      });

      group('errors', () {
        Future<void> failed(
          WidgetTester tester,
          void Function() fail,
        ) => openChat(
          tester,
          viewer: _member,
          locale: locale,
          seed: (world) {
            world
              ..seedChat()
              ..addMessage('e-1', 'Already here');
          },
          arrange: fail,
        );

        testWidgets('the chat call fails: the error with Retry, no '
            'composer', (tester) async {
          await failed(
            tester,
            () => FakeCallControl.instance.failNext(
              FakeChatRemoteDataSource.getByEventOp,
            ),
          );
          expect(find.text(l10n.chatLoadFailedTitle), findsOneWidget);
          expect(find.text(l10n.chatLoadFailedDescription), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetryLoad), findsOneWidget);
          expect(composer, findsNothing);
          expect(find.text('Already here'), findsNothing);
        });

        testWidgets('the messages call fails: the same error', (tester) async {
          await failed(
            tester,
            () => FakeCallControl.instance.failNext(
              FakeChatRemoteDataSource.listMessagesOp,
            ),
          );
          expect(find.text(l10n.chatLoadFailedTitle), findsOneWidget);
          expect(composer, findsNothing);
        });

        testWidgets('offline: the error with Retry; Retry loads the chat '
            'once the network is back', (tester) async {
          await failed(
            tester,
            () => FakeCallControl.instance.failNextOffline(
              FakeChatRemoteDataSource.getByEventOp,
            ),
          );
          expect(find.text(l10n.chatLoadFailedTitle), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetryLoad), findsOneWidget);
          await tester.tap(buttonLabelled(l10n.chatRetryLoad));
          await settle(tester);
          expect(find.text(l10n.chatLoadFailedTitle), findsNothing);
          expect(find.text('Already here'), findsOneWidget);
          expect(composer, findsOneWidget);
        });

        testWidgets('a timeout: the same error', (tester) async {
          await failed(
            tester,
            () => FakeCallControl.instance.failNextTimeout(
              FakeChatRemoteDataSource.getByEventOp,
            ),
          );
          expect(find.text(l10n.chatLoadFailedTitle), findsOneWidget);
        });

        testWidgets('a chat that does not exist: "Chat not found", nothing '
            'to retry', (tester) async {
          await openChat(
            tester,
            viewer: _member,
            locale: locale,
            seed: (world) => world.seedChat(phase: FakeChatPhase.draft),
          );
          expect(find.text(l10n.chatNotFoundTitle), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetryLoad), findsNothing);
          expect(composer, findsNothing);
        });

        testWidgets('a non-member: "Chat available to participants only", '
            'nothing to retry', (tester) async {
          await openChat(
            tester,
            viewer: _member,
            locale: locale,
            seed: (world) => world.seedChat(relation: FakeChatRelation.none),
          );
          expect(find.text(l10n.chatMembersOnlyTitle), findsOneWidget);
          expect(find.text(l10n.chatMembersOnlyDescription), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetryLoad), findsNothing);
        });
      });

      group('history in pages of 50 (S1 step 4)', () {
        Future<void> open(WidgetTester tester, {int count = 120}) => openChat(
          tester,
          viewer: _member,
          locale: locale,
          seed: (world) {
            world
              ..seedChat()
              ..addMessages('e-1', count);
          },
        );

        testWidgets('the latest 50 load first, newest at the bottom', (
          tester,
        ) async {
          await open(tester);
          expect(
            server().listRequests.where(
              (r) => r.before == null && r.after == null,
            ),
            hasLength(1),
          );
          expect(olderPages(), 0);
          expect(find.text('Message 120'), findsOneWidget);
          expect(find.text('Message 71'), findsNothing);
        });

        testWidgets('fewer than 50: one page, nothing more is asked', (
          tester,
        ) async {
          await open(tester, count: 12);
          await scrollUpTo(tester, 'Message 1');
          for (var i = 0; i < 3; i++) {
            await tester.drag(find.byType(ListView), const Offset(0, 700));
            await settle(tester);
          }
          expect(olderPages(), 0);
          expect(find.text('Message 1'), findsOneWidget);
        });

        testWidgets('scrolling up loads the next 50 older, in order', (
          tester,
        ) async {
          await open(tester);
          await scrollUpTo(tester, 'Message 70');
          // Message 70 is the newest of the older page: it was asked with
          // `before` the oldest message shown.
          expect(find.text('Message 70'), findsOneWidget);
          expect(olderPages(), greaterThanOrEqualTo(1));
          expect(
            tester.getTopLeft(find.text('Message 70')).dy,
            lessThan(tester.getTopLeft(find.text('Message 71')).dy),
          );
        });

        testWidgets('the whole history can be reached, then no more is '
            'asked', (tester) async {
          await open(tester);
          await scrollUpTo(tester, 'Message 1');
          expect(find.text('Message 1'), findsOneWidget);
          expect(olderPages(), 2);
          for (var i = 0; i < 3; i++) {
            await tester.drag(find.byType(ListView), const Offset(0, 700));
            await settle(tester);
          }
          expect(olderPages(), 2);
        });

        testWidgets('while an older page loads, a spinner sits at the top '
            'of the list', (tester) async {
          await open(tester);
          FakeCallControl.instance.hold(
            FakeChatRemoteDataSource.listMessagesOp,
          );
          for (var i = 0; i < 40; i++) {
            await tester.drag(find.byType(ListView), const Offset(0, 700));
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(
            find.descendant(
              of: find.byType(ListView),
              matching: find.byType(KezinProgress),
            ),
            findsOneWidget,
          );
          expect(composer, findsOneWidget);
          FakeCallControl.instance.release(
            FakeChatRemoteDataSource.listMessagesOp,
          );
          await settle(tester);
        });

        testWidgets('a failing older page keeps what is shown and can be '
            'asked again', (tester) async {
          await open(tester);
          FakeCallControl.instance.failNextOffline(
            FakeChatRemoteDataSource.listMessagesOp,
          );
          await scrollUpTo(tester, 'Message 71');
          expect(find.text(l10n.chatLoadFailedTitle), findsNothing);
          expect(find.text('Message 120'), findsNothing);
          // Back to the bottom: the latest messages are still there.
          for (var i = 0; i < 60; i++) {
            await tester.drag(find.byType(ListView), const Offset(0, -700));
            await tester.pump(const Duration(milliseconds: 50));
          }
          expect(find.text('Message 120'), findsOneWidget);
        });
      });
    });
  }
}
