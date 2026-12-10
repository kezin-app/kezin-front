// The worked example of `packages/client_test_support`: copy this file to
// start a UI matrix test. It shows the viewer set on the fake environment,
// a `ShownWhen` matrix, the loading-button rule, an offline state and the
// layout matrix, on the real screen with the real bloc, use cases and
// repository (only the remote data source is a fake).
import 'package:client_notifications/client_notifications.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);

/// The server answers the settings of the signed-in account only (a guest
/// gets 401, as the fake plays it): so the list is for a signed-in viewer
/// and a guest sees the load-failed state.
final _matrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the settings list',
    brq: 'BRQ-10 R1, S2 (per-account notification settings)',
    when: {_member, _unverifiedPhone},
    finder: () => find.byType(KezinListView),
  ),
  ShownWhen(
    'the load-failed state with Retry',
    brq: 'BRQ-10 R1 (nothing to show without an account)',
    when: {_guest},
    finder: () => find.byType(KezinStateView),
  ),
];

Finder _retryButton() => find.descendant(
  of: find.byType(KezinStateView),
  matching: find.byType(KezinButton),
);

void main() {
  Future<ClientTestRouter> pump(
    WidgetTester tester,
    ClientViewer viewer, {
    Locale locale = const Locale('en'),
  }) async {
    final env = await ClientFakeEnvironment.create(viewer: viewer);
    addTearDown(env.dispose);
    return pumpClientRoutes(
      tester,
      routes: clientNotificationsRoutes,
      path: ClientNotificationsPaths.settings,
      locale: locale,
    );
  }

  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in const [_guest, _member, _unverifiedPhone]) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await pump(tester, viewer, locale: locale);
          expectShownWhen(_matrix, viewer);
        });
      }
    }
  });

  group('load failures', () {
    testWidgets('offline shows the load-failed state and no settings', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNextOffline(
        FakeNotificationSettingsRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      final l10n = await ClientNotificationsLocalizations.delegate.load(
        const Locale('en'),
      );
      expect(find.text(l10n.notificationsLoadFailedTitle), findsOneWidget);
      expect(find.byType(KezinListView), findsNothing);
      expect(
        FakeCallControl.instance.calls(
          FakeNotificationSettingsRemoteDataSource.getOp,
        ),
        1,
      );
    });
  });

  group('loading shows on the Retry button alone', () {
    testWidgets('a retry that succeeds', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(
        FakeNotificationSettingsRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retryButton(),
        operation: FakeNotificationSettingsRemoteDataSource.getOp,
      );
      expect(find.byType(KezinListView), findsOneWidget);
    });

    testWidgets('a retry that fails again', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      FakeCallControl.instance.failNext(
        FakeNotificationSettingsRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retryButton(),
        operation: FakeNotificationSettingsRemoteDataSource.getOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(KezinStateView), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('notification settings', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await layout.pump(
        tester,
        routes: clientNotificationsRoutes,
        path: ClientNotificationsPaths.settings,
      );
      expect(find.byType(KezinListView), findsOneWidget);
    });
  });
}
