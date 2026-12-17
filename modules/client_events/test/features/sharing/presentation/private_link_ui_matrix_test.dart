import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../event_page/support/event_page_ui_support.dart';

const _en = Locale('en');
const _signedIn = ClientViewer.signedIn();
const _failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');
final _path = ClientEventsPaths.privateLinkOf('e-1');

void _organizerOfPrivate(FakeEventWorld world) => world.seedEvent(
  type: 'private',
  relation: FakeEventRelation.organizer,
);

FakePrivateLink _link() =>
    sl<FakeInvitationRemoteDataSource>().linkOf('e-1') ??
    (throw StateError('no link'));

/// Raises the use limit by [times] with the field's increment button.
Future<void> _stepUses(WidgetTester tester, int times) async {
  final increment = find
      .descendant(
        of: find.byType(KezinNumberField),
        matching: find.byType(KezinIconButton),
      )
      .last;
  for (var i = 0; i < times; i++) {
    await tester.ensureVisible(increment);
    await tester.tap(increment);
    await tester.pump();
  }
}

/// The clipboard, as the platform channel answers it; the text copied.
String? _copied;

void _mockClipboard(WidgetTester tester) {
  _copied = null;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        final arguments = call.arguments as Map<Object?, Object?>;
        _copied = arguments['text'] as String?;
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
}

void _withLink(FakeEventWorld world) {
  _organizerOfPrivate(world);
  sl<FakeInvitationRemoteDataSource>().seedLink('e-1');
}

/// «Ссылка-приглашение» (BRQ-07 S3, R3, R11, A3, AC5, AC6, AC14, AC15): the
/// Organizer of a Private Event creates, limits, copies, shares, regenerates
/// and revokes the one active link; nobody else ever sees it.
void main() {
  final l10n = l10nOf(_en);

  group('who may see the link (BRQ-07 4.2, AC14)', () {
    testWidgets('the Organizer of a Private Event sees the link', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      expect(
        find.textContaining('https://example.test/i/tok-'),
        findsOneWidget,
      );
      expect(buttonLabelled(l10n.privateLinkCopy), findsOneWidget);
      expect(buttonLabelled(l10n.privateLinkShare), findsOneWidget);
      expect(buttonLabelled(l10n.privateLinkRegenerate), findsOneWidget);
      expect(buttonLabelled(l10n.privateLinkRevoke), findsOneWidget);
    });

    testWidgets('a guest is refused by the server: error state, never the '
        'link', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: ClientViewer.guest,
        seed: _withLink,
      );
      expect(textOf(l10n.privateLinkLoadErrorTitle), findsOneWidget);
      expect(find.textContaining('example.test/i/'), findsNothing);
      expect(buttonLabelled(l10n.privateLinkCreate), findsNothing);
    });

    testWidgets('a member who is not the Organizer never sees the link', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: (world) {
          world.seedEvent(type: 'private', relation: FakeEventRelation.going);
          sl<FakeInvitationRemoteDataSource>().seedLink('e-1');
        },
      );
      expect(textOf(l10n.privateLinkLoadErrorTitle), findsOneWidget);
      expect(find.textContaining('example.test/i/'), findsNothing);
      expect(buttonLabelled(l10n.privateLinkRegenerate), findsNothing);
      expect(buttonLabelled(l10n.privateLinkRevoke), findsNothing);
    });

    testWidgets('a Public Event has no private link to create', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: (world) => world.seedEvent(relation: FakeEventRelation.organizer),
      );
      expect(textOf(l10n.privateLinkLoadErrorTitle), findsOneWidget);
      expect(buttonLabelled(l10n.privateLinkCreate), findsNothing);
      expect(sl<FakeInvitationRemoteDataSource>().linkOf('e-1'), isNull);
    });

    testWidgets('an Organizer who blocked the viewer: not found, no link', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: (world) {
          world.seedEvent(type: 'private').blockedByOrganizer = true;
          sl<FakeInvitationRemoteDataSource>().seedLink('e-1');
        },
      );
      expect(textOf(l10n.privateLinkLoadErrorTitle), findsOneWidget);
      expect(find.textContaining('example.test/i/'), findsNothing);
    });
  });

  group('the link and its limits (BRQ-07 S3, R11, AC15)', () {
    testWidgets('no link yet: the empty state offers Create', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _organizerOfPrivate,
      );
      expect(textOf(l10n.privateLinkEmptyTitle), findsOneWidget);
      expect(buttonLabelled(l10n.privateLinkCreate), findsOneWidget);
      expect(buttonLabelled(l10n.privateLinkCopy), findsNothing);
      expect(buttonLabelled(l10n.privateLinkRevoke), findsNothing);
    });

    testWidgets('Create sends no limits: no expiry date, no use limit, valid '
        'until the start', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _organizerOfPrivate,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkCreate));
      final link = _link();
      expect(link.expiresAt, isNull);
      expect(link.maxUses, isNull);
      expect(find.textContaining('https://example.test/i/'), findsOneWidget);
      final start = almatyWall(seededEvent().startAt);
      expect(textOf(l10n.privateLinkValidUntil(start, start)), findsOneWidget);
      expect(textOf(l10n.privateLinkUses(0)), findsOneWidget);
      expect(buttonLabelled(l10n.privateLinkCreate), findsNothing);
    });

    testWidgets('only one active link: another device created it first, the '
        'screen reloads and shows it', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _organizerOfPrivate,
      );
      sl<FakeInvitationRemoteDataSource>().seedLink('e-1');
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkCreate));
      expect(find.textContaining('https://example.test/i/'), findsOneWidget);
      expect(buttonLabelled(l10n.privateLinkCreate), findsNothing);
    });

    testWidgets('an event that started takes no new link: a Snackbar says '
        'so', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: (world) => world.seedEvent(
          type: 'private',
          relation: FakeEventRelation.organizer,
          startAt: world.now().subtract(const Duration(hours: 1)),
        ),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkCreate));
      expect(textOf(l10n.privateLinkErrorStarted), findsOneWidget);
      expect(sl<FakeInvitationRemoteDataSource>().linkOf('e-1'), isNull);
    });

    testWidgets('uses of a limited link are shown', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: (world) {
          _organizerOfPrivate(world);
          sl<FakeInvitationRemoteDataSource>().seedLink(
            'e-1',
            maxUses: 5,
            usesCount: 2,
          );
        },
      );
      expect(textOf(l10n.privateLinkUsesOf(2, 5)), findsOneWidget);
    });

    testWidgets('Copy puts the link on the clipboard and shows "Copied"', (
      tester,
    ) async {
      _mockClipboard(tester);
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkCopy));
      expect(textOf(l10n.privateLinkCopied), findsOneWidget);
      expect(_copied, 'https://example.test/i/${_link().token}');
    });

    testWidgets('Share hands the link to the OS share sheet', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkShare));
      expect(
        sl<FakeSystemShare>().shared.single.text,
        'https://example.test/i/${_link().token}',
      );
    });

    testWidgets('limits: a use limit is saved together with the form', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      await _stepUses(tester, 5);
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkSaveLimits));
      expect(_link().maxUses, 5);
      expect(textOf(l10n.privateLinkUsesOf(0, 5)), findsOneWidget);
    });

    testWidgets('limits: a use limit below the uses so far is refused with '
        'a message', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: (world) {
          _organizerOfPrivate(world);
          sl<FakeInvitationRemoteDataSource>().seedLink('e-1', usesCount: 3);
        },
      );
      await _stepUses(tester, 2);
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkSaveLimits));
      expect(textOf(l10n.privateLinkErrorMaxUses), findsOneWidget);
      expect(_link().maxUses, isNull);
    });
  });

  group('Regenerate and Revoke ask first (BRQ-07 S3 step 4, AC6)', () {
    testWidgets('Regenerate: cancelling changes nothing and sends nothing', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      final before = _link().token;
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkRegenerate));
      expect(textOf(l10n.privateLinkRegenerateTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkCancel));
      expect(
        callsOf(FakeInvitationRemoteDataSource.regeneratePrivateLinkOp),
        0,
      );
      expect(_link().token, before);
    });

    testWidgets('Regenerate: confirming gives a new link, the old one stops '
        'working', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      final before = _link().token;
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkRegenerate));
      await tapAndSettle(
        tester,
        buttonLabelled(l10n.privateLinkRegenerate).last,
      );
      expect(_link().token, isNot(before));
      expect(find.textContaining(before), findsNothing);
      expect(find.textContaining(_link().token), findsOneWidget);
    });

    testWidgets('Revoke: cancelling changes nothing and sends nothing', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkRevoke));
      expect(textOf(l10n.privateLinkRevokeTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkCancel));
      expect(callsOf(FakeInvitationRemoteDataSource.revokePrivateLinkOp), 0);
      expect(_link().token, isNotEmpty);
    });

    testWidgets('Revoke: confirming removes the link, the empty state '
        'returns', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkRevoke));
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkRevoke).last);
      expect(sl<FakeInvitationRemoteDataSource>().linkOf('e-1'), isNull);
      expect(textOf(l10n.privateLinkEmptyTitle), findsOneWidget);
      expect(find.textContaining('example.test/i/'), findsNothing);
    });
  });

  group('load states (BRQ-05 A12, NFR-08)', () {
    testWidgets('first load shows the loading state, then the link', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
        arrange: () => FakeCallControl.instance.hold(
          FakeInvitationRemoteDataSource.getPrivateLinkOp,
        ),
      );
      expect(find.byType(KezinProgress), findsOneWidget);
      expect(find.textContaining('example.test/i/'), findsNothing);
      FakeCallControl.instance.release(
        FakeInvitationRemoteDataSource.getPrivateLinkOp,
      );
      await settleClient(tester);
      expect(find.byType(KezinProgress), findsNothing);
      expect(find.textContaining('example.test/i/'), findsOneWidget);
    });

    testWidgets('no network: the error state with Retry, Retry recovers', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
        arrange: () => FakeCallControl.instance.failNextOffline(
          FakeInvitationRemoteDataSource.getPrivateLinkOp,
        ),
      );
      expect(textOf(l10n.privateLinkLoadErrorTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkRetry));
      expect(find.textContaining('example.test/i/'), findsOneWidget);
    });
  });

  group('loading on the right button (project design rules)', () {
    testWidgets('Create: success', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _organizerOfPrivate,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateLinkCreate),
        operation: FakeInvitationRemoteDataSource.createPrivateLinkOp,
      );
    });

    testWidgets('Create: failure', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _organizerOfPrivate,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateLinkCreate),
        operation: FakeInvitationRemoteDataSource.createPrivateLinkOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.privateLinkCreate), findsOneWidget);
    });

    testWidgets('Save limits: success', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateLinkSaveLimits),
        operation: FakeInvitationRemoteDataSource.updatePrivateLinkOp,
      );
    });

    testWidgets('Save limits: failure', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateLinkSaveLimits),
        operation: FakeInvitationRemoteDataSource.updatePrivateLinkOp,
        failWith: _failure,
      );
    });

    Future<void> confirmed(
      WidgetTester tester, {
      required String label,
      required String operation,
      required bool fail,
    }) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
      );
      await tapAndSettle(tester, buttonLabelled(label));
      final calls = FakeCallControl.instance..hold(operation);
      if (fail) calls.failNext(operation);
      await tester.tap(buttonLabelled(label).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final button = buttonLabelled(label);
      expect(button, findsOneWidget);
      expect(isLoadingAction(tester.widget(button)), isTrue);
      expect(findLoadingActions(), findsOneWidget);
      expect(callsOf(operation), 1);
      await tester.tap(button, warnIfMissed: false);
      await tester.pump();
      expect(callsOf(operation), 1);
      calls.release(operation);
      await settleClient(tester);
      expect(findLoadingActions(), findsNothing);
    }

    testWidgets('Regenerate: success', (tester) async {
      await confirmed(
        tester,
        label: l10n.privateLinkRegenerate,
        operation: FakeInvitationRemoteDataSource.regeneratePrivateLinkOp,
        fail: false,
      );
    });

    testWidgets('Regenerate: failure', (tester) async {
      await confirmed(
        tester,
        label: l10n.privateLinkRegenerate,
        operation: FakeInvitationRemoteDataSource.regeneratePrivateLinkOp,
        fail: true,
      );
      expect(buttonLabelled(l10n.privateLinkRegenerate), findsOneWidget);
    });

    testWidgets('Revoke: success', (tester) async {
      await confirmed(
        tester,
        label: l10n.privateLinkRevoke,
        operation: FakeInvitationRemoteDataSource.revokePrivateLinkOp,
        fail: false,
      );
    });

    testWidgets('Revoke: failure', (tester) async {
      await confirmed(
        tester,
        label: l10n.privateLinkRevoke,
        operation: FakeInvitationRemoteDataSource.revokePrivateLinkOp,
        fail: true,
      );
      expect(buttonLabelled(l10n.privateLinkRevoke), findsOneWidget);
    });

    testWidgets('Retry of the load: success', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
        arrange: () => FakeCallControl.instance.failNext(
          FakeInvitationRemoteDataSource.getPrivateLinkOp,
        ),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateLinkRetry),
        operation: FakeInvitationRemoteDataSource.getPrivateLinkOp,
      );
    });

    testWidgets('Retry of the load: failure', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
        arrange: () => FakeCallControl.instance.failNext(
          FakeInvitationRemoteDataSource.getPrivateLinkOp,
        ),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateLinkRetry),
        operation: FakeInvitationRemoteDataSource.getPrivateLinkOp,
        failWith: _failure,
      );
    });
  });

  group('in Russian', () {
    testWidgets('the Organizer sees the link and its actions', (tester) async {
      const ru = Locale('ru');
      final ruL10n = l10nOf(ru);
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _withLink,
        locale: ru,
      );
      expect(buttonLabelled(ruL10n.privateLinkCopy), findsOneWidget);
      expect(buttonLabelled(ruL10n.privateLinkRevoke), findsOneWidget);
      expect(find.textContaining('example.test/i/'), findsOneWidget);
    });
  });

  testClientLayouts('the private link screen with a limited link', (
    tester,
    layout,
  ) async {
    final env = await ClientFakeEnvironment.create(viewer: _signedIn);
    addTearDown(env.dispose);
    _organizerOfPrivate(eventWorld);
    sl<FakeInvitationRemoteDataSource>().seedLink(
      'e-1',
      maxUses: 250,
      usesCount: 120,
      expiresAt: eventWorld.now().add(const Duration(days: 1)),
    );
    await layout.pump(tester, routes: eventPageRoutes, path: _path);
  });

  testClientLayouts('the private link screen without a link', (
    tester,
    layout,
  ) async {
    final env = await ClientFakeEnvironment.create(viewer: _signedIn);
    addTearDown(env.dispose);
    _organizerOfPrivate(eventWorld);
    await layout.pump(tester, routes: eventPageRoutes, path: _path);
  });
}
