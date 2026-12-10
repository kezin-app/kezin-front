// The block confirmation (`/block/:userId`) and the blocked users list
// (`/blocked-users`), BRQ-11 S3, R6, A4, AC7, spec 111.4, on the real
// routes, blocs, use cases and repository, with the blocks server faked.
import 'package:client_safety/client_safety.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/safety_ui_support.dart';

String _blockPath([String userId = 'user-2', String name = 'Dana Serikova']) =>
    ClientSafetyPaths.blockOf(userId: userId, name: name);

void main() {
  late ClientSafetyLocalizations l10n;
  setUp(() async => l10n = await l10nOf());

  Finder confirm() => buttonLabelled(l10n.blockConfirm);

  group('block confirmation', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in [member, suspended]) {
        testWidgets('${viewer.label} in ${locale.languageCode}: the effects '
            'then Confirm, nothing yet blocked', (tester) async {
          await startEnv(tester, viewer);
          server.seedPerson('user-2', 'Dana Serikova');
          final l = await l10nOf(locale);
          await pumpSafety(tester, _blockPath(), locale: locale);
          expect(find.text(l.blockConfirmTitle), findsOneWidget);
          expect(find.text('Dana Serikova'), findsOneWidget);
          // R6: what blocking does, as the BRQ states it.
          expect(find.text(l.blockEffects), findsOneWidget);
          expect(buttonLabelled(l.blockConfirm), findsOneWidget);
          expect(buttonLabelled(l.reportFormCancel), findsOneWidget);
          // "Also report" is offered separately, after the block (R6).
          expect(find.text(l.blockAlsoReport), findsNothing);
          expect(find.text(l.blockedTitle), findsNothing);
          expect(server.blockEntries, isEmpty);
          expect(
            allText(tester),
            isNot(matches(forbiddenFor(locale.languageCode))),
          );
        });
      }
    }

    testWidgets('Confirm blocks at once: blocked state, Done, Also report, a '
        'snackbar with Undo', (tester) async {
      await startEnv(tester, member);
      server.seedPerson('user-2', 'Dana Serikova');
      await pumpSafety(tester, _blockPath());
      await tester.tap(confirm());
      await settleClient(tester);
      expect(server.blockEntries.single.blockedUser.userId, 'user-2');
      expect(find.text(l10n.blockedTitle), findsOneWidget);
      expect(find.text(l10n.blockedBody), findsOneWidget);
      expect(buttonLabelled(l10n.reportSentDone), findsOneWidget);
      expect(buttonLabelled(l10n.blockAlsoReport), findsOneWidget);
      expect(confirm(), findsNothing);
      expect(find.text(l10n.blockSnackbar('Dana Serikova')), findsOneWidget);
      expect(find.text(l10n.blockUndo), findsOneWidget);
    });

    testWidgets('Undo removes the block', (tester) async {
      await startEnv(tester, member);
      server.seedPerson('user-2', 'Dana Serikova');
      await pumpSafety(tester, _blockPath());
      await tester.tap(confirm());
      await settleClient(tester);
      await tester.tap(find.text(l10n.blockUndo));
      await settleClient(tester);
      expect(server.blockEntries, isEmpty);
      expect(
        FakeCallControl.instance.calls(FakeBlocksRemoteDataSource.deleteOp),
        1,
      );
    });

    testWidgets('Also report opens a report of the person (a block is not a '
        'report, R6)', (tester) async {
      await startEnv(tester, member);
      server.seedPerson('user-2', 'Dana Serikova');
      final shell = await pumpSafety(tester, _blockPath());
      expect(
        FakeCallControl.instance.calls(FakeReportsRemoteDataSource.createOp),
        0,
      );
      await tester.tap(confirm());
      await settleClient(tester);
      await tester.tap(buttonLabelled(l10n.blockAlsoReport));
      await settleClient(tester);
      expect(find.text(l10n.reportFormTitle), findsWidgets);
      expect(
        server.reportsFiled,
        isEmpty,
        reason: 'nothing is filed by itself',
      );
      expect(shell.signInRequested, isFalse);
    });

    testWidgets('Cancel changes nothing', (tester) async {
      await startEnv(tester, member);
      server.seedPerson('user-2', 'Dana Serikova');
      await pumpSafety(tester, _blockPath());
      await tester.tap(buttonLabelled(l10n.reportFormCancel));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeBlocksRemoteDataSource.createOp),
        0,
      );
      expect(server.blockEntries, isEmpty);
    });

    testWidgets('blocking oneself is impossible: the refusal is localized and '
        'no block exists', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _blockPath('user-1', 'Me'));
      await tester.tap(confirm());
      await settleClient(tester);
      expect(find.text(l10n.blockErrorSelf), findsOneWidget);
      expect(find.text(l10n.blockedTitle), findsNothing);
      expect(server.blockEntries, isEmpty);
    });

    testWidgets('a moderator cannot be blocked (R6)', (tester) async {
      await startEnv(tester, member);
      server.seedPerson(
        'mod-1',
        'Moderator',
        kind: FakeSafetyPersonKind.moderator,
      );
      await pumpSafety(tester, _blockPath('mod-1', 'Moderator'));
      await tester.tap(confirm());
      await settleClient(tester);
      expect(find.text(l10n.blockErrorNotAllowed), findsOneWidget);
      expect(find.text(l10n.blockedTitle), findsNothing);
      expect(server.blockEntries, isEmpty);
    });

    testWidgets('an unknown person', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _blockPath('ghost', 'Ghost'));
      await tester.tap(confirm());
      await settleClient(tester);
      expect(find.text(l10n.blockErrorNotFound), findsOneWidget);
    });

    testWidgets('offline: an error with Retry; Retry blocks (A4)', (
      tester,
    ) async {
      await startEnv(tester, member);
      server.seedPerson('user-2', 'Dana Serikova');
      await pumpSafety(tester, _blockPath());
      FakeCallControl.instance.failNextOffline(
        FakeBlocksRemoteDataSource.createOp,
      );
      await tester.tap(confirm());
      await settleClient(tester);
      expect(find.text(l10n.blockErrorOffline), findsOneWidget);
      expect(server.blockEntries, isEmpty);
      expect(confirm(), findsOneWidget, reason: 'still on the confirm step');
      await tester.tap(find.text(l10n.reportFormRetry));
      await settleClient(tester);
      expect(server.blockEntries, hasLength(1));
      expect(find.text(l10n.blockedTitle), findsOneWidget);
    });

    testWidgets('a generic failure', (tester) async {
      await startEnv(tester, member);
      server.seedPerson('user-2', 'Dana Serikova');
      await pumpSafety(tester, _blockPath());
      FakeCallControl.instance.failNext(FakeBlocksRemoteDataSource.createOp);
      await tester.tap(confirm());
      await settleClient(tester);
      expect(find.text(l10n.blockErrorGeneric), findsOneWidget);
      expect(server.blockEntries, isEmpty);
    });

    testWidgets('a guest cannot block (the server answers 401; the app guard '
        'sends guests to sign-in)', (tester) async {
      await startEnv(tester, guest);
      server.seedPerson('user-2', 'Dana Serikova');
      await pumpSafety(tester, _blockPath());
      await tester.tap(confirm());
      await settleClient(tester);
      expect(find.text(l10n.blockedTitle), findsNothing);
      expect(server.blockEntries, isEmpty);
    });

    testWidgets('loading: Block succeeds', (tester) async {
      await startEnv(tester, member);
      server.seedPerson('user-2', 'Dana Serikova');
      await pumpSafety(tester, _blockPath());
      await expectActionLoadsOnItsButton(
        tester,
        button: confirm(),
        operation: FakeBlocksRemoteDataSource.createOp,
      );
      expect(find.text(l10n.blockedTitle), findsOneWidget);
    });

    testWidgets('loading: Block fails', (tester) async {
      await startEnv(tester, member);
      server.seedPerson('user-2', 'Dana Serikova');
      await pumpSafety(tester, _blockPath());
      await expectActionLoadsOnItsButton(
        tester,
        button: confirm(),
        operation: FakeBlocksRemoteDataSource.createOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(confirm(), findsOneWidget);
    });

    testClientLayouts('block confirmation with a long name', (
      tester,
      layout,
    ) async {
      await startEnv(tester, member);
      await layout.pump(
        tester,
        routes: clientSafetyRoutes,
        path: _blockPath('user-2', longText('Dana-Serikova-Zhumabekova ', 90)),
      );
      expect(find.byType(KezinBlockConfirmation), findsOneWidget);
    });
  });

  group('blocked users list', () {
    void seedThree() {
      server
        ..seedBlock('b-1', 'Aigerim', at: DateTime.utc(2030))
        ..seedBlock('b-2', 'Bolat', at: DateTime.utc(2030, 1, 3))
        ..seedBlock(
          'b-3',
          longText('Zhumabekova-Aigerim ', 80),
          at: DateTime.utc(2030, 1, 2),
        );
    }

    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('the list, newest first, an Unblock per row in '
          '${locale.languageCode}', (tester) async {
        await startEnv(tester, member);
        seedThree();
        final l = await l10nOf(locale);
        await pumpSafety(
          tester,
          ClientSafetyPaths.blockedUsers,
          locale: locale,
        );
        expect(find.text(l.blockedUsersTitle), findsOneWidget);
        expect(buttonLabelled(l.blockedUsersUnblock), findsNWidgets(3));
        expect(find.byType(KezinAvatar), findsNWidgets(3));
        expect(
          tester.getTopLeft(find.text('Bolat')).dy <
              tester.getTopLeft(find.text('Aigerim')).dy,
          isTrue,
          reason: 'newest block first',
        );
        expect(find.text(l.blockedUsersEmptyTitle), findsNothing);
        expect(
          allText(tester),
          isNot(matches(forbiddenFor(locale.languageCode))),
        );
      });
    }

    testWidgets('empty state', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      expect(find.text(l10n.blockedUsersEmptyTitle), findsOneWidget);
      expect(find.text(l10n.blockedUsersEmptyDescription), findsOneWidget);
      expect(buttonLabelled(l10n.blockedUsersUnblock), findsNothing);
    });

    testWidgets('a guest sees nobody (401)', (tester) async {
      await startEnv(tester, guest);
      seedThree();
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      expect(find.text('Aigerim'), findsNothing);
      expect(buttonLabelled(l10n.blockedUsersUnblock), findsNothing);
    });

    testWidgets('a suspended user still manages their blocks', (tester) async {
      await startEnv(tester, suspended);
      seedThree();
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      expect(buttonLabelled(l10n.blockedUsersUnblock), findsNWidgets(3));
    });

    testWidgets('Unblock removes that row alone, silently', (tester) async {
      await startEnv(tester, member);
      seedThree();
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      await tester.tap(buttonLabelled(l10n.blockedUsersUnblock).first);
      await settleClient(tester);
      expect(find.text('Bolat'), findsNothing);
      expect(find.text('Aigerim'), findsOneWidget);
      expect(
        server.blockEntries.map((e) => e.blockedUser.userId),
        unorderedEquals(['b-1', 'b-3']),
      );
    });

    testWidgets('the last Unblock shows the empty state', (tester) async {
      await startEnv(tester, member);
      server.seedBlock('b-1', 'Aigerim');
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      await tester.tap(buttonLabelled(l10n.blockedUsersUnblock));
      await settleClient(tester);
      expect(find.text(l10n.blockedUsersEmptyTitle), findsOneWidget);
    });

    testWidgets('a failed Unblock keeps the row and says why', (tester) async {
      await startEnv(tester, member);
      server.seedBlock('b-1', 'Aigerim');
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      FakeCallControl.instance.failNextOffline(
        FakeBlocksRemoteDataSource.deleteOp,
      );
      await tester.tap(buttonLabelled(l10n.blockedUsersUnblock));
      await settleClient(tester);
      expect(find.text('Aigerim'), findsOneWidget);
      expect(find.text(l10n.blockErrorOffline), findsOneWidget);
    });

    testWidgets('loading: Unblock loads on its own row, others disabled: '
        'success', (tester) async {
      await startEnv(tester, member);
      server.seedBlock('b-1', 'Aigerim');
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.blockedUsersUnblock),
        operation: FakeBlocksRemoteDataSource.deleteOp,
      );
    });

    testWidgets('loading: Unblock failure', (tester) async {
      await startEnv(tester, member);
      server.seedBlock('b-1', 'Aigerim');
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.blockedUsersUnblock),
        operation: FakeBlocksRemoteDataSource.deleteOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text('Aigerim'), findsOneWidget);
    });

    testWidgets('while one Unblock runs the other rows cannot start one', (
      tester,
    ) async {
      await startEnv(tester, member);
      seedThree();
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      FakeCallControl.instance.hold(FakeBlocksRemoteDataSource.deleteOp);
      await tester.tap(buttonLabelled(l10n.blockedUsersUnblock).first);
      await tester.pump(const Duration(milliseconds: 100));
      final rows = tester
          .widgetList<KezinButton>(buttonLabelled(l10n.blockedUsersUnblock))
          .toList();
      expect(rows.where((b) => b.loading), hasLength(1));
      expect(rows.where((b) => !b.loading && b.onPressed != null), isEmpty);
      FakeCallControl.instance.release(FakeBlocksRemoteDataSource.deleteOp);
      await settleClient(tester);
    });

    testWidgets('offline load: Retry loads on its button', (tester) async {
      await startEnv(tester, member);
      seedThree();
      FakeCallControl.instance.failNextOffline(
        FakeBlocksRemoteDataSource.listOp,
      );
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      expect(find.text(l10n.reportFormOfflineTitle), findsOneWidget);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.reportFormRetry),
        operation: FakeBlocksRemoteDataSource.listOp,
      );
      expect(buttonLabelled(l10n.blockedUsersUnblock), findsNWidgets(3));
    });

    testWidgets('a failed retry keeps the error', (tester) async {
      await startEnv(tester, member);
      FakeCallControl.instance.failNext(FakeBlocksRemoteDataSource.listOp);
      await pumpSafety(tester, ClientSafetyPaths.blockedUsers);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.reportFormRetry),
        operation: FakeBlocksRemoteDataSource.listOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.safetyErrorTitle), findsOneWidget);
    });

    testClientLayouts('blocked users with long names', (tester, layout) async {
      await startEnv(tester, member);
      seedThree();
      await layout.pump(
        tester,
        routes: clientSafetyRoutes,
        path: ClientSafetyPaths.blockedUsers,
      );
      expect(find.byType(KezinAvatar), findsWidgets);
    });
  });
}
