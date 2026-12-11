// The "Log out" row of the Profile tab (`ProfileSignOutGroup`): an
// irreversible action asks first in a Dialog (project design rule), and
// confirming hands the sign-out to the shell (BRQ-01 FR-010).
import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/profile/presentation/widgets/profile_sign_out_group.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

late ClientProfileLocalizations _l10n;

final _routes = <AutoRoute>[
  NamedRouteDef(
    name: 'SignOutHostRoute',
    path: '/sign-out-host',
    builder: (context, data) =>
        const Scaffold(body: SafeArea(child: ProfileSignOutGroup())),
  ),
];

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(
    viewer: const ClientViewer.signedIn(),
  );
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  return pumpClientRoutes(
    tester,
    routes: _routes,
    path: '/sign-out-host',
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

bool _loggedOutRequested(ClientTestRouter shell) => shell
    .coreNavigation
    .state
    .pendingCommands
    .any((command) => command.toString().contains('loggedOut'));

void main() {
  for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
    group('in ${locale.languageCode}', () {
      testWidgets('the row asks before it logs out; Dismiss changes nothing', (
        tester,
      ) async {
        final shell = await _pump(tester, locale: locale);
        expect(find.text(_l10n.profileEditLogout), findsOneWidget);
        await tester.tap(find.text(_l10n.profileEditLogout));
        await settleClient(tester);
        expect(find.text(_l10n.profileEditLogoutDialogTitle), findsOneWidget);
        expect(find.text(_l10n.profileEditLogoutDialogMessage), findsOneWidget);
        await tester.tap(find.text(_l10n.dismiss));
        await settleClient(tester);
        expect(find.text(_l10n.profileEditLogoutDialogTitle), findsNothing);
        expect(_loggedOutRequested(shell), isFalse);
      });

      testWidgets('confirming hands the sign-out to the shell', (
        tester,
      ) async {
        final shell = await _pump(tester, locale: locale);
        await tester.tap(find.text(_l10n.profileEditLogout));
        await settleClient(tester);
        // The dialog's own action, the last "Log out" on screen.
        await tester.tap(find.text(_l10n.profileEditLogout).last);
        await settleClient(tester);
        expect(_loggedOutRequested(shell), isTrue);
      });
    });
  }

  testClientLayouts('the log out row and its dialog', (tester, layout) async {
    final env = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(),
    );
    addTearDown(env.dispose);
    await layout.pump(tester, routes: _routes, path: '/sign-out-host');
    await tester.tap(find.byType(KezinSettingsRow));
    await settleClient(tester);
    expect(find.byType(KezinSettingsRow), findsOneWidget);
  });
}
