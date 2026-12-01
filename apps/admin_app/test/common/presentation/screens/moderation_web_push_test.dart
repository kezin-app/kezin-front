import 'package:admin_app/src/common/presentation/widgets/sidebar_account_menu.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// A browser that was never asked, recording what the shell asks of it.
class _Browser implements StaffWebPushGateway {
  WebPushPermission permissionNow = WebPushPermission.notAsked;
  bool shown = false;
  int requests = 0;
  bool tokenDeleted = false;

  @override
  Future<WebPushPermission> permission() async => permissionNow;

  @override
  Future<WebPushPermission> requestPermission() async {
    requests++;
    return permissionNow = WebPushPermission.granted;
  }

  @override
  Future<String?> token() async => 'fcm-token';

  @override
  Future<void> deleteToken() async => tokenDeleted = true;

  @override
  Future<bool> wasPromptShown() async => shown;

  @override
  Future<void> markPromptShown() async => shown = true;
}

/// Story 202.13 in the shell: the explanation after sign-in, the browser
/// prompt only from its button, and the cleanup on sign-out (BRQ-13 A2).
void main() {
  usePackageAssets();

  late _Browser browser;
  late ShellHarness harness;

  setUp(() async {
    browser = _Browser();
    harness = await ShellHarness.create(webPush: browser);
  });
  tearDown(() => harness.dispose());

  testWidgets('nothing is asked before sign-in', (tester) async {
    await harness.pump(tester);
    expect(find.text('Allow notifications'), findsNothing);
    expect(browser.requests, 0);
  });

  testWidgets('after sign-in the Dialog explains; Allow opens the prompt', (
    tester,
  ) async {
    await harness.pump(tester);
    await harness.signIn(tester, StaffRole.moderator);
    await ShellHarness.settle(tester);

    expect(find.text('Get deadline alerts in your browser'), findsOneWidget);
    expect(browser.requests, 0);

    await tester.tap(find.text('Allow notifications'));
    await ShellHarness.settle(tester);
    expect(browser.requests, 1);
    expect(find.text('Get deadline alerts in your browser'), findsNothing);
  });

  testWidgets('Not now keeps the Dialog away on the next sign-in', (
    tester,
  ) async {
    await harness.pump(tester);
    await harness.signIn(tester, StaffRole.moderator);
    await ShellHarness.settle(tester);
    await tester.tap(find.text('Not now'));
    await ShellHarness.settle(tester);
    expect(browser.requests, 0);
    expect(browser.shown, isTrue);

    // A new session of another member opens a fresh shell.
    await harness.signIn(tester, StaffRole.admin);
    await ShellHarness.settle(tester);
    expect(find.text('Get deadline alerts in your browser'), findsNothing);
  });

  testWidgets('signing out unregisters this browser', (tester) async {
    browser.permissionNow = WebPushPermission.granted;
    await harness.pump(tester);
    await harness.signIn(tester, StaffRole.moderator);
    await ShellHarness.settle(tester);

    await tester.tap(find.byType(SidebarAccountMenu));
    await ShellHarness.settle(tester);
    await tester.tap(find.text('Sign out'));
    await ShellHarness.settle(tester);
    await tester.tap(find.text('Sign out').last);
    await ShellHarness.settle(tester);

    expect(browser.tokenDeleted, isTrue);
    verify(
      () => harness.navigation.add(const CoreNavigationEvent.loggedOut()),
    ).called(1);
  });
}
