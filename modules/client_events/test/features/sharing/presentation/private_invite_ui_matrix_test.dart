import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../event_page/support/event_page_ui_support.dart';

const _en = Locale('en');
const _signedIn = ClientViewer.signedIn();
const _failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');
const _token = 'tok-1';
final _path = ClientEventsPaths.privateInviteOf(_token);

FakeInvitationRemoteDataSource get _invitations =>
    sl<FakeInvitationRemoteDataSource>();

/// A Private Event with an active private link (the token is `tok-1`).
FakeEvent _privateWithLink(
  FakeEventWorld world, {
  String state = 'published',
  DateTime? startAt,
  int? maxUses,
  int usesCount = 0,
  DateTime? expiresAt,
}) {
  final event = world.seedEvent(
    type: 'private',
    state: state,
    startAt: startAt,
  );
  _invitations.seedLink(
    'e-1',
    maxUses: maxUses,
    usesCount: usesCount,
    expiresAt: expiresAt,
  );
  return event;
}

/// A private link page (BRQ-07 S5, R3, R6, A3, A8, AC5, AC10, AC11): what
/// anyone holding the link may see (title, date, Organizer name and
/// "Private", never an address, Meeting Point, participants or chat), and how
/// a guest and a signed-in person join.
void main() {
  final l10n = l10nOf(_en);

  void expectNoPrivateData() {
    expect(find.textContaining('Kok-Zhailau trail head'), findsNothing);
    expect(find.textContaining('Medeu parking'), findsNothing);
    expect(textOf(l10nOf(_en).eventMembersTitle), findsNothing);
    expect(buttonLabelled(l10nOf(_en).eventPageChatEntry), findsNothing);
    expect(find.textContaining('Dana Seitkali'), findsNothing);
  }

  group('a valid link', () {
    for (final viewer in [ClientViewer.guest, _signedIn]) {
      testWidgets('${viewer.label}: title, date, Organizer and "Private", '
          'nothing else', (tester) async {
        await openScreen(
          tester,
          path: _path,
          viewer: viewer,
          seed: _privateWithLink,
        );
        final start = almatyWall(seededEvent().startAt);
        expect(textOf('Sunday hike to Kok-Zhailau'), findsOneWidget);
        expect(textOf(l10n.privateInvitePrivate), findsOneWidget);
        expect(textOf(l10n.privateInviteWhen(start, start)), findsOneWidget);
        expect(textOf(l10n.privateInviteOrganizer('Aida Nur')), findsOneWidget);
        expect(textOf(l10n.privateInviteHidden), findsOneWidget);
        expect(buttonLabelled(l10n.privateInviteJoin), findsOneWidget);
        expectNoPrivateData();
        expect(find.textContaining('An easy hike'), findsNothing);
      });
    }
  });

  group('a link that no longer works (BRQ-07 A3, AC5, AC15)', () {
    final cases = <(String, void Function(FakeEventWorld world))>[
      (
        'an unknown token',
        (world) {
          world.seedEvent(type: 'private');
          _invitations.seedLink('e-1').token = 'other';
        },
      ),
      (
        'a revoked link',
        (world) {
          world.seedEvent(type: 'private');
        },
      ),
      (
        'an expired link',
        (world) => _privateWithLink(
          world,
          expiresAt: world.now().subtract(const Duration(minutes: 1)),
        ),
      ),
      (
        'a used-up link (max 5 uses, 5 used)',
        (world) => _privateWithLink(world, maxUses: 5, usesCount: 5),
      ),
      (
        'an event that started',
        (world) => _privateWithLink(
          world,
          startAt: world.now().subtract(const Duration(minutes: 5)),
        ),
      ),
    ];
    for (final viewer in [ClientViewer.guest, _signedIn]) {
      for (final (name, seed) in cases) {
        testWidgets('${viewer.label}: $name', (tester) async {
          await openScreen(tester, path: _path, viewer: viewer, seed: seed);
          expect(textOf(l10n.privateInviteInvalidTitle), findsOneWidget);
          expect(textOf('Sunday hike to Kok-Zhailau'), findsNothing);
          expect(buttonLabelled(l10n.privateInviteJoin), findsNothing);
          expect(buttonLabelled(l10n.eventPageBack), findsOneWidget);
          expect(textOf(l10n.privateInvitePrivate), findsNothing);
          expectNoPrivateData();
        });
      }
    }

    testWidgets('an Organizer who blocked the viewer: the same "no longer '
        'valid", the block is not revealed (BRQ-05 A4)', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: (world) => _privateWithLink(world).blockedByOrganizer = true,
      );
      expect(textOf(l10n.privateInviteInvalidTitle), findsOneWidget);
      expect(textOf('Sunday hike to Kok-Zhailau'), findsNothing);
    });

    testWidgets('a link replaced by a new one stops working at once (AC6)', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: ClientViewer.guest,
        seed: (world) {
          _privateWithLink(world);
          _invitations.linkOf('e-1')?.token = 'tok-new';
        },
      );
      expect(textOf(l10n.privateInviteInvalidTitle), findsOneWidget);
    });
  });

  group('a cancelled event (BRQ-12 A11)', () {
    testWidgets('only a message: no date, no Join', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: ClientViewer.guest,
        seed: (world) => _privateWithLink(world, state: 'cancelled'),
      );
      expect(textOf(l10n.privateInviteCancelledTitle), findsOneWidget);
      expect(buttonLabelled(l10n.privateInviteJoin), findsNothing);
      expect(find.textContaining('Aida Nur'), findsNothing);
      expectNoPrivateData();
    });
  });

  group('Join (BRQ-07 S5 step 2, AC11, BRQ-01 S2)', () {
    testWidgets('a guest: the sign-in wall with the join_private_link action, '
        'the link is not redeemed', (tester) async {
      final shell = await openScreen(
        tester,
        path: _path,
        viewer: ClientViewer.guest,
        seed: _privateWithLink,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateInviteJoin));
      expect(shell.authWallRequested, isTrue);
      expect(
        shell.pendingIntents.single,
        const PendingAction(
          type: PendingAction.joinPrivateLinkType,
          token: _token,
        ),
      );
      expect(callsOf(FakeInvitationRemoteDataSource.redeemPrivateLinkOp), 0);
      expect(seededEvent().hasJoinRight, isFalse);
      expect(seededEvent().relation, FakeEventRelation.none);
    });

    testWidgets('signed in: the link is redeemed and the event page opens; '
        'nothing is joined yet', (tester) async {
      final shell = await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateInviteJoin));
      expect(callsOf(FakeInvitationRemoteDataSource.redeemPrivateLinkOp), 1);
      expect(shell.pushedPaths, contains(ClientEventsPaths.eventPageOf('e-1')));
      expect(seededEvent().hasJoinRight, isTrue);
      expect(
        seededEvent().relation,
        FakeEventRelation.none,
        reason: 'no join happens without the one-tap Join of the event page',
      );
      expect(callsOf(FakeParticipationRemoteDataSource.joinOp), 0);
    });

    testWidgets('the event was cancelled meanwhile: told so, nothing opens', (
      tester,
    ) async {
      final shell = await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
      );
      seededEvent().state = 'cancelled';
      // The page loaded as active; the redeem now answers "cancelled".
      await tapAndSettle(tester, buttonLabelled(l10n.privateInviteJoin));
      expect(textOf(l10n.privateInviteCancelledTitle), findsOneWidget);
      expect(buttonLabelled(l10n.privateInviteJoin), findsNothing);
      expect(
        shell.pushedPaths.where((path) => path.contains('/event/')),
        isEmpty,
      );
    });

    testWidgets('a server error: a Snackbar, the page stays', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
      );
      FakeCallControl.instance.failNext(
        FakeInvitationRemoteDataSource.redeemPrivateLinkOp,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.privateInviteJoin));
      expect(snackbar, findsOneWidget);
      expect(buttonLabelled(l10n.privateInviteJoin), findsOneWidget);
    });
  });

  group('load states', () {
    testWidgets('first load: the loading state, then the page', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
        arrange: () => FakeCallControl.instance.hold(
          FakeInvitationRemoteDataSource.previewPrivateLinkOp,
        ),
      );
      expect(textOf('Sunday hike to Kok-Zhailau'), findsNothing);
      expect(buttonLabelled(l10n.privateInviteJoin), findsNothing);
      FakeCallControl.instance.release(
        FakeInvitationRemoteDataSource.previewPrivateLinkOp,
      );
      await settleClient(tester);
      expect(textOf('Sunday hike to Kok-Zhailau'), findsOneWidget);
    });

    testWidgets('no network: the error with Retry, Retry recovers', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
        arrange: () => FakeCallControl.instance.failNextOffline(
          FakeInvitationRemoteDataSource.previewPrivateLinkOp,
        ),
      );
      expect(textOf(l10n.privateLinkLoadErrorTitle), findsOneWidget);
      expect(buttonLabelled(l10n.privateInviteJoin), findsNothing);
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkRetry));
      expect(textOf('Sunday hike to Kok-Zhailau'), findsOneWidget);
    });
  });

  group('loading on the right button (project design rules)', () {
    testWidgets('Join: success', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateInviteJoin),
        operation: FakeInvitationRemoteDataSource.redeemPrivateLinkOp,
      );
    });

    testWidgets('Join: failure', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateInviteJoin),
        operation: FakeInvitationRemoteDataSource.redeemPrivateLinkOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.privateInviteJoin), findsOneWidget);
    });

    testWidgets('Retry of the load: success', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
        arrange: () => FakeCallControl.instance.failNext(
          FakeInvitationRemoteDataSource.previewPrivateLinkOp,
        ),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateLinkRetry),
        operation: FakeInvitationRemoteDataSource.previewPrivateLinkOp,
      );
    });

    testWidgets('Retry of the load: failure', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        seed: _privateWithLink,
        arrange: () => FakeCallControl.instance.failNext(
          FakeInvitationRemoteDataSource.previewPrivateLinkOp,
        ),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.privateLinkRetry),
        operation: FakeInvitationRemoteDataSource.previewPrivateLinkOp,
        failWith: _failure,
      );
    });
  });

  testWidgets('in Russian the page reads in Russian', (tester) async {
    const ru = Locale('ru');
    final ruL10n = l10nOf(ru);
    await openScreen(
      tester,
      path: _path,
      viewer: ClientViewer.guest,
      seed: _privateWithLink,
      locale: ru,
    );
    expect(textOf(ruL10n.privateInvitePrivate), findsOneWidget);
    expect(buttonLabelled(ruL10n.privateInviteJoin), findsOneWidget);
  });

  for (final (name, seed) in <(String, void Function(FakeEventWorld world))>[
    (
      'the restricted view with a long title',
      (world) => _privateWithLink(world)
        ..title =
            'Воскресная прогулка на Кок-Жайляу с пикником, играми и '
            'чаепитием для всех желающих знакомиться и общаться'
        ..organizerName = 'Аружан Нурлановна Сыздыкова-Бекова',
    ),
    ('an invalid link', (world) => world.seedEvent(type: 'private')),
    (
      'a cancelled event',
      (world) => _privateWithLink(world, state: 'cancelled'),
    ),
  ]) {
    testClientLayouts('private link page: $name', (tester, layout) async {
      final env = await ClientFakeEnvironment.create();
      addTearDown(env.dispose);
      seed(eventWorld);
      await layout.pump(tester, routes: eventPageRoutes, path: _path);
    });
  }
}
