import 'package:client_test_support/client_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/chat_ui_support.dart';

const _member = ClientViewer.signedIn();
const _failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');
const _closed = (statusCode: 409, errorCode: 'CHAT_READ_ONLY');
const _tooFast = (statusCode: 429, errorCode: 'CHAT_RATE_LIMITED');

/// The loading-button rule for every action button of the chat: the progress
/// of an action shows as the loading state of the button that started it,
/// nowhere else (project design rules), for a success and for a failure.
void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    group('[${locale.languageCode}]', () {
      final l10n = l10nOf(locale);

      group('Send', () {
        Future<void> open(WidgetTester tester) async {
          await openChat(tester, viewer: _member, locale: locale);
          await typeMessage(tester, 'On my way');
        }

        testWidgets('success: the send button loads, the message is stored '
            'once', (tester) async {
          await open(tester);
          await expectActionLoadsOnItsButton(
            tester,
            button: sendButton(locale),
            operation: FakeChatRemoteDataSource.sendMessageOp,
          );
          expect(find.text('On my way'), findsOneWidget);
          expect(deliveredBubbles(KezinMessageDelivery.sent), findsOneWidget);
          expect(chatWorld.chat().messages, hasLength(1));
        });

        testWidgets('failure: the button returns to normal, the message is '
            'kept as not sent', (tester) async {
          await open(tester);
          await expectActionLoadsOnItsButton(
            tester,
            button: sendButton(locale),
            operation: FakeChatRemoteDataSource.sendMessageOp,
            failWith: _failure,
          );
          expect(find.text('On my way'), findsOneWidget);
          expect(deliveredBubbles(KezinMessageDelivery.failed), findsOneWidget);
          expect(buttonLabelled(l10n.chatRetry), findsOneWidget);
        });

        testWidgets('failure: the chat closed meanwhile', (tester) async {
          await open(tester);
          await expectActionLoadsOnItsButton(
            tester,
            button: sendButton(locale),
            operation: FakeChatRemoteDataSource.sendMessageOp,
            failWith: _closed,
          );
          // The message is dropped, the composer shows the closed notice.
          expect(find.text('On my way'), findsNothing);
          expect(find.text(l10n.chatClosed), findsOneWidget);
        });

        testWidgets('failure: sending too fast', (tester) async {
          await open(tester);
          await expectActionLoadsOnItsButton(
            tester,
            button: sendButton(locale),
            operation: FakeChatRemoteDataSource.sendMessageOp,
            failWith: _tooFast,
          );
          expect(deliveredBubbles(KezinMessageDelivery.failed), findsOneWidget);
        });

        testWidgets('a second tap while sending sends no second message', (
          tester,
        ) async {
          await open(tester);
          FakeCallControl.instance.hold(FakeChatRemoteDataSource.sendMessageOp);
          await tester.tap(sendButton(locale));
          await tester.pump();
          // The composer is empty and the button loading: type again and tap.
          await typeMessage(tester, 'A second one');
          await tester.tap(sendButton(locale), warnIfMissed: false);
          await tester.pump();
          expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 1);
          FakeCallControl.instance.release(
            FakeChatRemoteDataSource.sendMessageOp,
          );
          await settle(tester);
          expect(chatWorld.chat().messages, hasLength(1));
        });
      });

      group('Retry loading the chat', () {
        Future<void> open(WidgetTester tester) => openChat(
          tester,
          viewer: _member,
          locale: locale,
          arrange: () => FakeCallControl.instance.failNext(
            FakeChatRemoteDataSource.getByEventOp,
          ),
        );

        testWidgets('success: the chat opens', (tester) async {
          await open(tester);
          await expectActionLoadsOnItsButton(
            tester,
            button: buttonLabelled(l10n.chatRetryLoad),
            operation: FakeChatRemoteDataSource.getByEventOp,
          );
          expect(composer, findsOneWidget);
        });

        testWidgets('failure: the error stays with Retry back to normal', (
          tester,
        ) async {
          await open(tester);
          await expectActionLoadsOnItsButton(
            tester,
            button: buttonLabelled(l10n.chatRetryLoad),
            operation: FakeChatRemoteDataSource.getByEventOp,
            failWith: _failure,
          );
          expect(buttonLabelled(l10n.chatRetryLoad), findsOneWidget);
          expect(composer, findsNothing);
        });
      });
    });
  }
}
