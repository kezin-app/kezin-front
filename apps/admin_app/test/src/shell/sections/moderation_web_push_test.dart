import 'package:admin_moderation/admin_moderation.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// A browser that was never asked, recording what the shell asks of it.
class _Browser implements StaffWebPushGateway {
  WebPushPermission permissionNow = WebPushPermission.notAsked;
  bool shown = false;
  int requests = 0;

  @override
  FutureEither<WebPushPermission> permission() async => Right(permissionNow);

  @override
  FutureEither<WebPushPermission> requestPermission() async {
    requests++;
    return Right(permissionNow = WebPushPermission.granted);
  }

  @override
  FutureEither<String?> token() async => const Right('fcm-token');

  @override
  FutureEither<Unit> deleteToken() async => const Right(unit);

  @override
  FutureEither<bool> wasPromptShown() async => Right(shown);

  @override
  FutureEither<Unit> markPromptShown() async {
    shown = true;
    return const Right(unit);
  }
}

/// Story 202.13 in the shell: the explanation after sign-in, and the browser
/// prompt only from its button (BRQ-13 A2). The cleanup on sign-out belongs
/// to the app: `test/app/app_navigation_test.dart`.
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
    await harness.signIn(tester, AdminStaffRole.moderator);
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
    await harness.signIn(tester, AdminStaffRole.moderator);
    await ShellHarness.settle(tester);
    await tester.tap(find.text('Not now'));
    await ShellHarness.settle(tester);
    expect(browser.requests, 0);
    expect(browser.shown, isTrue);

    // A new session of another member opens a fresh shell.
    await harness.signIn(tester, AdminStaffRole.admin);
    await ShellHarness.settle(tester);
    expect(find.text('Get deadline alerts in your browser'), findsNothing);
  });
}
