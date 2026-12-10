import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../event_page/support/event_page_ui_support.dart';

const _en = Locale('en');
const _signedIn = ClientViewer.signedIn();
const _failure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');
final _path = ClientEventsPaths.inviteUsersOf('e-1');

FakeInvitationRemoteDataSource get _invitations =>
    sl<FakeInvitationRemoteDataSource>();

/// The check box of the person [name] in the found list.
Finder _person(String name) => find.byWidgetPredicate(
  (widget) => widget is KezinCheckbox && widget.label == name,
  description: 'check box of $name',
);

bool _enabled(WidgetTester tester, String name) =>
    tester.widget<KezinCheckbox>(_person(name)).availability ==
    KezinFieldAvailability.enabled;

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(EditableText), query);
  await settleClient(tester);
}

/// "Invite" (BRQ-07 S4, R5, R8, R9, A5-A7, AC7-AC9, AC16): search Kezin users
/// by display name, tick them (check boxes, never switches) and send in-app
/// invitations, 30 a day.
void main() {
  final l10n = l10nOf(_en);

  group('who is let in', () {
    testWidgets('a signed-in member sees the quota and the search', (
      tester,
    ) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      expect(textOf(l10n.inviteRemaining(30, 30)), findsOneWidget);
      expect(find.byType(EditableText), findsOneWidget);
      expect(buttonLabelled(l10n.inviteSend), findsOneWidget);
    });

    testWidgets('a guest is refused by the server: no quota, no people, '
        'Retry', (tester) async {
      await openScreen(tester, path: _path, viewer: ClientViewer.guest);
      expect(find.textContaining(l10n.inviteRemaining(30, 30)), findsNothing);
      expect(buttonLabelled(l10n.privateLinkRetry), findsOneWidget);
      await _search(tester, 'Ai');
      expect(find.byType(KezinCheckbox), findsNothing);
      expect(find.text('Aigerim Sadykova'), findsNothing);
    });
  });

  group('search by display name only (BRQ-07 R8, AC16)', () {
    testWidgets('a name finds matching people', (tester) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, 'aig');
      expect(_person('Aigerim Sadykova'), findsOneWidget);
      expect(_person('Aigul Nurlanova'), findsOneWidget);
      expect(_person('Timur Bekov'), findsNothing);
    });

    testWidgets('a phone number or an id finds nobody', (tester) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, '+77011234567');
      expect(find.byType(KezinCheckbox), findsNothing);
      expect(textOf(l10n.inviteNobodyFound), findsOneWidget);
      await _search(tester, 'u-20');
      expect(find.byType(KezinCheckbox), findsNothing);
      expect(textOf(l10n.inviteNobodyFound), findsOneWidget);
    });

    testWidgets('a blank query asks nothing', (tester) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, '   ');
      expect(find.byType(KezinCheckbox), findsNothing);
      expect(textOf(l10n.inviteNobodyFound), findsNothing);
    });

    testWidgets('people are picked with check boxes, never switches', (
      tester,
    ) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, 'ai');
      expect(find.byType(KezinCheckbox), findsWidgets);
      expect(find.byType(KezinSwitch), findsNothing);
    });

    testWidgets('a member and an already invited person are listed but '
        'cannot be ticked', (tester) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, 'ti');
      expect(_enabled(tester, 'Timur Bekov'), isFalse);
      expect(textOf(l10n.inviteAlreadyGoing), findsOneWidget);
      await _search(tester, 'aid');
      expect(_enabled(tester, 'Aidos Karimov'), isFalse);
      expect(textOf(l10n.inviteAlreadyInvited), findsOneWidget);
      expect(_enabled(tester, 'Aidos Karimov'), isFalse);
    });
  });

  group('send (BRQ-07 S4, R5, R9, AC7)', () {
    testWidgets('Send is off until someone is ticked, then counts them', (
      tester,
    ) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, 'aig');
      expect(
        tester.widget<KezinButton>(buttonLabelled(l10n.inviteSend)).onPressed,
        isNull,
      );
      await tapAndSettle(tester, _person('Aigerim Sadykova'));
      expect(buttonLabelled(l10n.inviteSendCount(1)), findsOneWidget);
      await tapAndSettle(tester, _person('Aigul Nurlanova'));
      expect(buttonLabelled(l10n.inviteSendCount(2)), findsOneWidget);
      await tapAndSettle(tester, _person('Aigul Nurlanova'));
      expect(buttonLabelled(l10n.inviteSendCount(1)), findsOneWidget);
    });

    testWidgets('sending invites the ticked people, shows "sent" and keeps '
        'them in the list as invited', (tester) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, 'aig');
      await tapAndSettle(tester, _person('Aigerim Sadykova'));
      await tapAndSettle(tester, buttonLabelled(l10n.inviteSendCount(1)));
      expect(_invitations.sent, [
        ['u-20'],
      ]);
      expect(textOf(l10n.inviteSent), findsOneWidget);
      expect(textOf(l10n.inviteRemaining(29, 30)), findsOneWidget);
      expect(_person('Aigerim Sadykova'), findsOneWidget);
      expect(_enabled(tester, 'Aigerim Sadykova'), isFalse);
      expect(textOf(l10n.inviteAlreadyInvited), findsWidgets);
      expect(buttonLabelled(l10n.inviteSend), findsOneWidget);
    });

    testWidgets('the 31st invitation of the day cannot be ticked: the limit '
        'is shown (BRQ-07 R5, A5, AC7)', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        arrange: () => _invitations.sentToday = 29,
      );
      await _search(tester, 'aig');
      await tapAndSettle(tester, _person('Aigerim Sadykova'));
      await tapAndSettle(tester, _person('Aigul Nurlanova'));
      expect(textOf(l10n.inviteLimitReached(30)), findsOneWidget);
      expect(buttonLabelled(l10n.inviteSendCount(1)), findsOneWidget);
    });

    testWidgets('no invitation left today: told so, nobody can be ticked', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        arrange: () => _invitations.sentToday = 30,
      );
      expect(textOf(l10n.inviteNoneLeft(30)), findsOneWidget);
      await _search(tester, 'aig');
      expect(_enabled(tester, 'Aigerim Sadykova'), isFalse);
      expect(
        tester.widget<KezinButton>(buttonLabelled(l10n.inviteSend)).onPressed,
        isNull,
      );
    });

    testWidgets('the server refuses a send over the limit: a message, the '
        'quota is read again', (tester) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, 'aig');
      await tapAndSettle(tester, _person('Aigerim Sadykova'));
      _invitations.sentToday = 30;
      await tapAndSettle(tester, buttonLabelled(l10n.inviteSendCount(1)));
      expect(textOf(l10n.inviteErrorLimit), findsOneWidget);
      expect(textOf(l10n.inviteNoneLeft(30)), findsOneWidget);
      expect(_invitations.sent, isEmpty);
    });

    testWidgets('a person who blocked the sender is not told apart: the '
        'send looks the same', (tester) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, 'aig');
      await tapAndSettle(tester, _person('Aigul Nurlanova'));
      await tapAndSettle(tester, buttonLabelled(l10n.inviteSendCount(1)));
      expect(textOf(l10n.inviteSent), findsOneWidget);
    });
  });

  group('an inviting restriction (BRQ-07 A6, R5, AC8)', () {
    void restrict() => _invitations.cooldown = (
      reason: 'Three spam reports in 30 days',
      until: eventWorld.now().add(const Duration(days: 20)),
      appealable: true,
    );

    testWidgets('shows the reason, the end and Appeal; nobody can be '
        'invited', (tester) async {
      final shell = await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        arrange: restrict,
      );
      expect(textOf(l10n.inviteRestricted), findsOneWidget);
      expect(textOf('Three spam reports in 30 days'), findsOneWidget);
      expect(textOf(l10n.inviteRemaining(30, 30)), findsNothing);
      expect(
        tester.widget<KezinTextField>(find.byType(KezinTextField)).availability,
        KezinFieldAvailability.disabled,
      );
      expect(
        tester.widget<KezinButton>(buttonLabelled(l10n.inviteSend)).onPressed,
        isNull,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventActionAppeal));
      expect(shell.pushedPaths.single, contains('appeal'));
    });

    testWidgets('without an appeal the Appeal action is absent', (
      tester,
    ) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        arrange: () => _invitations.cooldown = (
          reason: 'Closed',
          until: eventWorld.now().add(const Duration(days: 5)),
          appealable: false,
        ),
      );
      expect(textOf(l10n.inviteRestricted), findsOneWidget);
      expect(buttonLabelled(l10n.eventActionAppeal), findsNothing);
    });
  });

  group('load states', () {
    testWidgets('the quota fails: Retry loads it again', (tester) async {
      await openScreen(
        tester,
        path: _path,
        viewer: _signedIn,
        arrange: () => FakeCallControl.instance.failNextOffline(
          FakeInvitationRemoteDataSource.getQuotaOp,
        ),
      );
      expect(buttonLabelled(l10n.privateLinkRetry), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.privateLinkRetry));
      expect(textOf(l10n.inviteRemaining(30, 30)), findsOneWidget);
    });

    testWidgets('the search fails: a message, the screen stays', (
      tester,
    ) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      FakeCallControl.instance.failNext(
        FakeInvitationRemoteDataSource.searchCandidatesOp,
      );
      await _search(tester, 'aig');
      expect(textOf(l10n.privateLinkErrorGeneric), findsOneWidget);
      expect(find.byType(KezinCheckbox), findsNothing);
      expect(textOf(l10n.inviteRemaining(30, 30)), findsOneWidget);
    });
  });

  group('loading on the right button (project design rules)', () {
    Future<void> openWithOneTicked(WidgetTester tester) async {
      await openScreen(tester, path: _path, viewer: _signedIn);
      await _search(tester, 'aig');
      await tapAndSettle(tester, _person('Aigerim Sadykova'));
    }

    testWidgets('Send: success', (tester) async {
      await openWithOneTicked(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.inviteSendCount(1)),
        operation: FakeInvitationRemoteDataSource.sendInvitationsOp,
      );
    });

    testWidgets('Send: failure', (tester) async {
      await openWithOneTicked(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.inviteSendCount(1)),
        operation: FakeInvitationRemoteDataSource.sendInvitationsOp,
        failWith: _failure,
      );
      expect(buttonLabelled(l10n.inviteSendCount(1)), findsOneWidget);
    });
  });

  testWidgets('in Russian the screen reads in Russian', (tester) async {
    const ru = Locale('ru');
    final ruL10n = l10nOf(ru);
    await openScreen(tester, path: _path, viewer: _signedIn, locale: ru);
    expect(textOf(ruL10n.inviteRemaining(30, 30)), findsOneWidget);
    await _search(tester, 'aig');
    expect(_person('Aigerim Sadykova'), findsOneWidget);
  });

  testClientLayouts('invite with long names, a found list and a ticked '
      'person', (tester, layout) async {
    final env = await ClientFakeEnvironment.create(viewer: _signedIn);
    addTearDown(env.dispose);
    eventWorld.seedEvent();
    _invitations.candidates = [
      for (var i = 0; i < 6; i++)
        (
          userId: 'u-$i',
          name: 'Аружан Нурлановна Сыздыкова-Бекова номер $i',
          alreadyMember: i == 4,
          alreadyInvited: i == 5,
        ),
    ];
    await layout.pump(tester, routes: eventPageRoutes, path: _path);
    await tester.enterText(find.byType(EditableText), 'Аружан');
    await settleClient(tester);
    await tapAndSettle(tester, find.byType(KezinCheckbox).first);
  });

  testClientLayouts('invite under a restriction with a long reason', (
    tester,
    layout,
  ) async {
    final env = await ClientFakeEnvironment.create(viewer: _signedIn);
    addTearDown(env.dispose);
    eventWorld.seedEvent();
    _invitations.cooldown = (
      reason:
          'Три жалобы на спам за 30 дней: приглашать других пользователей '
          'нельзя до окончания ограничения',
      until: eventWorld.now().add(const Duration(days: 20)),
      appealable: true,
    );
    await layout.pump(tester, routes: eventPageRoutes, path: _path);
  });
}
