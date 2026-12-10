import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/chat_ui_support.dart';

/// What the chat of an event allows in each stage of the event (BRQ-09 A3, R3,
/// 4.3, 4.6, AC5): open until 7 days after the event ended, or 48 hours after
/// the cancellation; read-only after; a draft has no chat.
const _open = {
  FakeChatPhase.upcoming,
  FakeChatPhase.started,
  FakeChatPhase.completed,
  FakeChatPhase.cancelled,
};
const _readOnly = {FakeChatPhase.closed, FakeChatPhase.cancelledClosed};
const _hasHistory = {..._open, ..._readOnly};
const _cancelled = {FakeChatPhase.cancelled, FakeChatPhase.cancelledClosed};

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    group('event stages [${locale.languageCode}]', () {
      final l10n = l10nOf(locale);

      List<ShownWhen<FakeChatPhase>> matrix() => [
        ShownWhen(
          'the history',
          brq: 'BRQ-09 R3, AC5 (history stays readable)',
          when: _hasHistory,
          finder: () => find.text('Where is the entrance?'),
        ),
        ShownWhen(
          'the message composer',
          brq: 'BRQ-09 AC5 (the composer shows "Chat is closed")',
          when: _hasHistory,
          finder: () => composer,
        ),
        ShownWhen(
          'the notice "Chat is closed"',
          brq: 'BRQ-09 R3, AC5',
          when: _readOnly,
          finder: () => find.text(l10n.chatClosed),
        ),
        ShownWhen(
          'the system line "Event cancelled"',
          brq: 'BRQ-09 A3',
          when: _cancelled,
          finder: () => find.text('Event cancelled'),
        ),
        ShownWhen(
          'the empty-chat state',
          brq: 'BRQ-09 S1 step 1',
          when: const {},
          finder: () => find.text(l10n.chatEmptyTitle),
        ),
        ShownWhen(
          '"Chat not found"',
          brq: 'BRQ-09 4.3 (a draft has no chat)',
          when: const {FakeChatPhase.draft},
          finder: () => find.text(l10n.chatNotFoundTitle),
        ),
      ];

      for (final phase in FakeChatPhase.values) {
        testWidgets(phase.name, (tester) async {
          await openChat(
            tester,
            viewer: const ClientViewer.signedIn(),
            locale: locale,
            seed: (world) {
              world
                ..seedChat(phase: phase)
                ..addMessage('e-1', 'Where is the entrance?');
            },
          );
          expectShownWhen(matrix(), phase);
          if (_hasHistory.contains(phase)) {
            final composerWidget = tester.widget<KezinMessageComposer>(
              composer,
            );
            expect(
              composerWidget.enabled,
              !_readOnly.contains(phase),
              reason: 'the composer is writable exactly while the chat is open',
            );
            final send = tester.widget<KezinIconButton>(sendButton(locale));
            expect(send.onPressed, isNull, reason: 'nothing typed yet');
          }
        });
      }

      for (final phase in _open) {
        testWidgets('${phase.name}: a member writes and it is stored once', (
          tester,
        ) async {
          await openChat(
            tester,
            viewer: const ClientViewer.signedIn(),
            locale: locale,
            seed: (world) => world.seedChat(phase: phase),
          );
          await typeMessage(tester, 'I am late');
          await tester.tap(sendButton(locale));
          await settle(tester);
          expect(find.text('I am late'), findsOneWidget);
          expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 1);
          expect(
            deliveredBubbles(KezinMessageDelivery.sent),
            findsOneWidget,
            reason: 'the message shows as sent',
          );
        });
      }

      for (final phase in _readOnly) {
        testWidgets(
          '${phase.name}: typing in the closed composer sends nothing',
          (tester) async {
            await openChat(
              tester,
              viewer: const ClientViewer.signedIn(),
              locale: locale,
              seed: (world) => world.seedChat(phase: phase),
            );
            await tester.enterText(composerInput, 'Still there?');
            await tester.pump();
            final send = tester.widget<KezinIconButton>(sendButton(locale));
            expect(send.onPressed, isNull);
            await tester.tap(sendButton(locale), warnIfMissed: false);
            await settle(tester);
            expect(callsOf(FakeChatRemoteDataSource.sendMessageOp), 0);
          },
        );
      }

      testWidgets('an empty chat of an open event shows the empty state and '
          'the composer', (tester) async {
        await openChat(
          tester,
          viewer: const ClientViewer.signedIn(),
          locale: locale,
        );
        expect(find.text(l10n.chatEmptyTitle), findsOneWidget);
        expect(find.text(l10n.chatEmptyDescription), findsOneWidget);
        expect(composer, findsOneWidget);
      });

      testWidgets('an empty chat of a closed event shows the empty state and '
          'the notice', (tester) async {
        await openChat(
          tester,
          viewer: const ClientViewer.signedIn(),
          locale: locale,
          seed: (world) => world.seedChat(phase: FakeChatPhase.closed),
        );
        expect(find.text(l10n.chatEmptyTitle), findsOneWidget);
        expect(find.text(l10n.chatClosed), findsOneWidget);
      });
    });
  }
}
