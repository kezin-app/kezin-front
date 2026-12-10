import 'package:client_chats/src/features/event_chat/presentation/helpers/chat_format.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/chat_ui_support.dart';

const _member = ClientViewer.signedIn();

/// Writing in the chat (BRQ-09 S1 step 2, A4-A7, R2, AC6).
void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    group('send [${locale.languageCode}]', () {
      final l10n = l10nOf(locale);

      Future<void> open(
        WidgetTester tester, {
        ClientViewer viewer = _member,
        void Function()? arrange,
      }) => openChat(
        tester,
        viewer: viewer,
        locale: locale,
        arrange: arrange,
      );

      KezinIconButton send(WidgetTester tester) =>
          tester.widget<KezinIconButton>(sendButton(locale));

      group('the text rules (A5, R2)', () {
        testWidgets('nothing typed: send is off', (tester) async {
          await open(tester);
          expect(send(tester).onPressed, isNull);
        });

        testWidgets('blank text: send is off and nothing is sent', (
          tester,
        ) async {
          await open(tester);
          await typeMessage(tester, '   ');
          expect(send(tester).onPressed, isNull);
          await tester.tap(sendButton(locale), warnIfMissed: false);
          await settle(tester);
          expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 0);
        });

        testWidgets('1 character: send is on', (tester) async {
          await open(tester);
          await typeMessage(tester, 'a');
          expect(send(tester).onPressed, isNotNull);
        });

        testWidgets('1 799 characters: send on, no counter', (tester) async {
          await open(tester);
          await typeMessage(tester, 'a' * 1799);
          expect(send(tester).onPressed, isNotNull);
          expect(find.text(l10n.chatCounter(1799, 2000)), findsNothing);
        });

        testWidgets('1 800 characters: the counter shows, send on', (
          tester,
        ) async {
          await open(tester);
          await typeMessage(tester, 'a' * 1800);
          expect(find.text(l10n.chatCounter(1800, 2000)), findsOneWidget);
          expect(send(tester).onPressed, isNotNull);
          expect(
            tester.widget<KezinMessageComposer>(composer).counterError,
            isFalse,
          );
        });

        testWidgets('2 000 characters: the limit itself is allowed', (
          tester,
        ) async {
          await open(tester);
          await typeMessage(tester, 'a' * 2000);
          expect(find.text(l10n.chatCounter(2000, 2000)), findsOneWidget);
          expect(send(tester).onPressed, isNotNull);
        });

        testWidgets('2 001 characters: send is off, the counter is in error, '
            'nothing is sent', (tester) async {
          await open(tester);
          await typeMessage(tester, 'a' * 2001);
          expect(find.text(l10n.chatCounter(2001, 2000)), findsOneWidget);
          expect(
            tester.widget<KezinMessageComposer>(composer).counterError,
            isTrue,
          );
          expect(send(tester).onPressed, isNull);
          await tester.tap(sendButton(locale), warnIfMissed: false);
          await settle(tester);
          expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 0);
        });

        testWidgets('the length counts after trimming', (tester) async {
          await open(tester);
          await typeMessage(tester, '${' ' * 50}${'a' * 2000}${' ' * 50}');
          expect(send(tester).onPressed, isNotNull);
        });
      });

      group('a send that works', () {
        testWidgets('the message appears at the bottom, the composer is '
            'cleared, it is stored once', (tester) async {
          await open(tester);
          await typeMessage(tester, 'I am late');
          await tester.tap(sendButton(locale));
          await settle(tester);
          expect(find.text('I am late'), findsOneWidget);
          expect(deliveredBubbles(KezinMessageDelivery.sent), findsOneWidget);
          expect(
            tester.widget<EditableText>(composerInput).controller.text,
            isEmpty,
          );
          expect(chatWorld.chat().messages, hasLength(1));
          expect(chatWorld.chat().messages.single.text, 'I am late');
        });

        testWidgets('a message with a link keeps it as plain text', (
          tester,
        ) async {
          await open(tester);
          await typeMessage(tester, 'Map: https://example.org/m');
          await tester.tap(sendButton(locale));
          await settle(tester);
          expect(find.text('Map: https://example.org/m'), findsOneWidget);
          expect(find.text(l10n.chatLinkWarning), findsOneWidget);
        });

        testWidgets('the text is trimmed', (tester) async {
          await open(tester);
          await typeMessage(tester, '  hello  ');
          await tester.tap(sendButton(locale));
          await settle(tester);
          expect(chatWorld.chat().messages.single.text, 'hello');
        });
      });

      group('a send that fails: "not sent - retry" (A4)', () {
        Future<void> failFirstSend(
          WidgetTester tester,
          void Function() fail,
        ) async {
          await open(tester);
          fail();
          await typeMessage(tester, 'Waiting for you');
          await tester.tap(sendButton(locale));
          await settle(tester);
        }

        testWidgets('offline: the message stays with Retry, nothing stored', (
          tester,
        ) async {
          await failFirstSend(
            tester,
            () => FakeCallControl.instance.failNextOffline(
              FakeChatRemoteDataSource.sendMessageOp,
            ),
          );
          expect(find.text('Waiting for you'), findsOneWidget);
          expect(deliveredBubbles(KezinMessageDelivery.failed), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetry), findsOneWidget);
          expect(chatWorld.chat().messages, isEmpty);
        });

        testWidgets('a server error: the same', (tester) async {
          await failFirstSend(
            tester,
            () => FakeCallControl.instance.failNext(
              FakeChatRemoteDataSource.sendMessageOp,
            ),
          );
          expect(deliveredBubbles(KezinMessageDelivery.failed), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetry), findsOneWidget);
        });

        testWidgets('Retry sends the same message once: no duplicate', (
          tester,
        ) async {
          await failFirstSend(
            tester,
            () => FakeCallControl.instance.failNextOffline(
              FakeChatRemoteDataSource.sendMessageOp,
            ),
          );
          await tester.tap(buttonLabelled(l10n.chatRetry));
          await settle(tester);
          expect(find.text('Waiting for you'), findsOneWidget);
          expect(deliveredBubbles(KezinMessageDelivery.sent), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetry), findsNothing);
          expect(chatWorld.chat().messages, hasLength(1));
          expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 2);
        });

        testWidgets('Retry that fails again keeps the one message with '
            'Retry', (tester) async {
          await failFirstSend(
            tester,
            () => FakeCallControl.instance.failNextOffline(
              FakeChatRemoteDataSource.sendMessageOp,
              times: 2,
            ),
          );
          await tester.tap(buttonLabelled(l10n.chatRetry));
          await settle(tester);
          expect(find.text('Waiting for you'), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetry), findsOneWidget);
          expect(chatWorld.chat().messages, isEmpty);
        });

        testWidgets('the unsent message survives leaving the chat and '
            'coming back (NFR-08)', (tester) async {
          await failFirstSend(
            tester,
            () => FakeCallControl.instance.failNextOffline(
              FakeChatRemoteDataSource.sendMessageOp,
            ),
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
          await reopenChat(tester, locale: locale);
          expect(find.text('Waiting for you'), findsOneWidget);
          expect(deliveredBubbles(KezinMessageDelivery.failed), findsOneWidget);
          await tester.tap(buttonLabelled(l10n.chatRetry));
          await settle(tester);
          expect(deliveredBubbles(KezinMessageDelivery.sent), findsOneWidget);
          expect(chatWorld.chat().messages, hasLength(1));
        });

        testWidgets(
          'the chat closed while writing: the message is dropped, the '
          'composer shows the closed notice',
          (tester) async {
            await failFirstSend(
              tester,
              () => chatWorld.chat().phase = FakeChatPhase.closed,
            );
            expect(find.text('Waiting for you'), findsNothing);
            expect(find.text(l10n.chatClosed), findsOneWidget);
            expect(
              tester.widget<KezinMessageComposer>(composer).enabled,
              isFalse,
            );
          },
        );

        for (final failWith in <({int statusCode, String errorCode})?>[
          null,
          (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
        ]) {
          testWidgets(
            'Retry shows its loading state on its own button: a resend that '
            '${failWith == null ? 'succeeds' : 'fails'}',
            (tester) async {
              await failFirstSend(
                tester,
                () => FakeCallControl.instance.failNextOffline(
                  FakeChatRemoteDataSource.sendMessageOp,
                ),
              );
              await expectActionLoadsOnItsButton(
                tester,
                button: buttonLabelled(l10n.chatRetry),
                operation: FakeChatRemoteDataSource.sendMessageOp,
                failWith: failWith,
              );
            },
          );
        }
      });

      group('sending too fast (A6, AC6)', () {
        testWidgets('the 11th message: the composer pauses with the reason '
            'and the message can be retried', (tester) async {
          await open(
            tester,
            arrange: () => FakeCallControl.instance.failNext(
              FakeChatRemoteDataSource.sendMessageOp,
              statusCode: 429,
              errorCode: 'CHAT_RATE_LIMITED',
              retryAt: DateTime.now().add(const Duration(minutes: 1)),
            ),
          );
          await typeMessage(tester, 'Eleven');
          await tester.tap(sendButton(locale));
          await settle(tester);
          expect(find.text(l10n.chatRateLimited), findsOneWidget);
          expect(
            tester.widget<KezinMessageComposer>(composer).enabled,
            isFalse,
          );
          expect(deliveredBubbles(KezinMessageDelivery.failed), findsOneWidget);
          expect(chatWorld.chat().messages, isEmpty);
        });
      });

      group('a suspended or banned account (A7)', () {
        final until = DateTime.now().add(const Duration(days: 5));

        testWidgets(
          'suspended: a refused send shows "You can\'t write in chats until '
          '<date>" and keeps nothing',
          (tester) async {
            await open(
              tester,
              viewer: ClientViewer.suspended(blockedUntil: until),
            );
            await typeMessage(tester, 'Let me in');
            await tester.tap(sendButton(locale));
            await settle(tester);
            final date = chatDateLabel(until, locale.toLanguageTag());
            expect(find.text(l10n.chatRestrictedUntil(date)), findsOneWidget);
            expect(
              tester.widget<KezinMessageComposer>(composer).enabled,
              isFalse,
            );
            expect(find.text('Let me in'), findsNothing);
            expect(chatWorld.chat().messages, isEmpty);
          },
        );

        testWidgets(
          'banned with no end date: the refused send is never silent, the '
          'message is not stored and no date is invented',
          (tester) async {
            await open(tester, viewer: const ClientViewer.banned());
            await typeMessage(tester, 'Let me in');
            await tester.tap(sendButton(locale));
            await settle(tester);
            expect(find.text(l10n.chatNotSent), findsOneWidget);
            expect(find.text('Let me in'), findsNothing);
            expect(chatWorld.chat().messages, isEmpty);
            expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 1);
          },
        );

        testWidgets(
          'SKIPPED: a restricted viewer sees the composer replaced by the '
          'notice before any send (A7): needs a contract change (the chat '
          'view or the session must carry the restriction and blocked_until)',
          (tester) async {},
          skip: true,
        );
      });
    });
  }

  testWidgets('shared texts exist in every locale', (tester) async {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      expect(sharedL10nOf(locale).messageSend, isNotEmpty);
      expect(l10nOf(locale).chatRetry, isNotEmpty);
    }
  });
}
