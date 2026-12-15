import 'package:admin_app/app/app.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../modules/design_system/test/support/package_assets.dart';
import '../support/browser_history.dart';
import '../support/shell_harness.dart';

/// The addresses the app leaves in the browser history, and what Back and
/// Forward show.
void main() {
  usePackageAssets();

  const signedOut = StaffSessionState(status: StateStatus.success());
  const ended = StaffSessionState(
    status: StateStatus.success(),
    endReason: StaffSessionEndReason.idle,
    shellOwnerId: 'staff-moderator',
  );

  late ShellHarness harness;
  late BrowserHistory browser;

  setUp(() async {
    harness = await ShellHarness.create();
    await sl.unregister<StaffSessionBloc>();
    sl
      ..registerFactory<StaffSessionBloc>(() => harness.sessionBloc)
      ..registerSingleton<Talker>(Talker());
  });

  tearDown(() => harness.dispose());

  Future<void> wait(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  /// The app freshly loaded at [address], before the session is checked.
  Future<void> pumpApp(WidgetTester tester, String address) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    browser = BrowserHistory(tester, address);
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('the splash of a deep link stays out of the history', (
    tester,
  ) async {
    await pumpApp(tester, '/home/users');
    expect(browser.entries, ['/home/users']);

    await harness.signIn(tester, AdminStaffRole.moderator);
    await wait(tester);

    expect(browser.entries, ['/home/users']);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Back after sign-out shows sign-in at its own address', (
    tester,
  ) async {
    await pumpApp(tester, '/');
    await harness.signIn(tester, AdminStaffRole.moderator);
    await wait(tester);
    await tester.tap(find.text('Users'));
    await wait(tester);
    await tester.tap(find.text('Compliance'));
    await wait(tester);

    await harness.emit(tester, signedOut);
    await wait(tester);
    expect(browser.address, '/sign-in');

    for (var i = browser.position; i > 0; i--) {
      await browser.back();
      await wait(tester);
      expect(browser.address, '/sign-in');
      expect(browser.position, i - 1);
    }
    expect(find.byType(EditableText), findsNWidgets(2));
  });

  testWidgets('another staff member after an idle sign-out gets the home '
      'address', (tester) async {
    await pumpApp(tester, '/home/users/profile/user-1');
    await harness.signIn(tester, AdminStaffRole.moderator);
    await wait(tester);
    await harness.emit(tester, ended);

    await harness.signIn(tester, AdminStaffRole.admin);
    await wait(tester);

    expect(browser.address, '/home');
  });

  testWidgets('the same staff member after an idle sign-out keeps the '
      'address', (tester) async {
    await pumpApp(tester, '/home/users');
    await harness.signIn(tester, AdminStaffRole.moderator);
    await wait(tester);
    await harness.emit(tester, ended);
    expect(browser.address, '/home/users');

    await harness.signIn(tester, AdminStaffRole.moderator);
    await wait(tester);

    expect(browser.address, '/home/users');
  });

  testWidgets('browser Back asks before it drops unsaved input', (
    tester,
  ) async {
    await pumpApp(tester, '/');
    await harness.signIn(tester, AdminStaffRole.moderator);
    await wait(tester);
    await tester.tap(find.text('Places'));
    await wait(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Add place'));
    await wait(tester);
    final formAddress = browser.address;
    await tester.enterText(find.byType(EditableText).first, 'Новое место');

    await browser.back();
    await wait(tester);
    expect(find.text('Discard unsaved changes?'), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, 'Keep editing'));
    await wait(tester);

    expect(browser.address, formAddress);
    expect(find.text('Новое место'), findsOneWidget);

    await browser.back();
    await wait(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Discard changes'));
    await wait(tester);

    expect(find.text('Новое место'), findsNothing);
    expect(find.text('Add a place'), findsNothing);
  });
}
