import 'dart:async';

import 'package:admin_app/app/app.dart';
import 'package:admin_app/src/shell/sidebar_account_menu.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' show Either, Right, Unit, unit;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

import '../../../../modules/design_system/test/support/package_assets.dart';
import '../support/shell_harness.dart';

class _MockBrowser extends Mock implements StaffWebPushGateway {}

class _MockWebPushBloc extends Mock implements StaffWebPushBloc {}

/// What the app does with the session commands of `CoreNavigationBloc`.
void main() {
  usePackageAssets();

  const signOut = StaffSessionEvent.signOutRequested();
  const check = StaffSessionEvent.checkRequested();

  late _MockBrowser browser;
  late ShellHarness harness;

  setUp(() async {
    browser = _MockBrowser();
    when(
      browser.permission,
    ).thenAnswer((_) async => const Right(WebPushPermission.granted));
    when(browser.token).thenAnswer((_) async => const Right('fcm-token'));
    when(browser.deleteToken).thenAnswer((_) async => const Right(unit));
    harness = await ShellHarness.create(webPush: browser);
    await sl.unregister<StaffSessionBloc>();
    sl
      ..registerFactory<StaffSessionBloc>(() => harness.sessionBloc)
      ..registerSingleton<Talker>(Talker());
  });

  tearDown(() => harness.dispose());

  /// The app with a moderator signed in.
  Future<CoreNavigationBloc> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 100));
    await harness.signIn(tester, AdminStaffRole.moderator);
    clearInteractions(harness.sessionBloc);
    return tester.element(find.byType(MaterialApp)).read<CoreNavigationBloc>();
  }

  testWidgets('an authenticated command checks the session', (tester) async {
    final navigation = await pumpApp(tester);

    navigation.add(const CoreNavigationEvent.authenticated());
    await ShellHarness.settle(tester);

    verify(() => harness.sessionBloc.add(check)).called(1);
    verifyNever(() => harness.sessionBloc.add(signOut));
  });

  testWidgets('a logout command signs the staff member out', (tester) async {
    final navigation = await pumpApp(tester);

    navigation.add(const CoreNavigationEvent.loggedOut());
    await ShellHarness.settle(tester);

    verify(() => harness.sessionBloc.add(signOut)).called(1);
    verifyNever(() => harness.sessionBloc.add(check));
  });

  testWidgets('signing out unregisters this browser', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byType(SidebarAccountMenu));
    await ShellHarness.settle(tester);
    await tester.tap(find.text('Sign out'));
    await ShellHarness.settle(tester);
    verifyNever(browser.deleteToken);
    await tester.tap(find.text('Sign out').last);
    await ShellHarness.settle(tester);

    verify(browser.deleteToken).called(1);
    verify(() => harness.sessionBloc.add(signOut)).called(1);
  });

  testWidgets('the token is removed, then the sign-out is requested', (
    tester,
  ) async {
    final removal = Completer<Either<Failure, Unit>>();
    when(browser.deleteToken).thenAnswer((_) => removal.future);
    final navigation = await pumpApp(tester);
    final history = tester
        .widget<CoreNavigationListener>(find.byType(CoreNavigationListener))
        .router
        .navigationHistory;

    navigation.add(const CoreNavigationEvent.loggedOut());
    await ShellHarness.settle(tester);
    verify(browser.deleteToken).called(1);
    verifyNever(() => harness.sessionBloc.add(signOut));
    expect(history.isUrlStateMarkedForReplace, isFalse);

    // The address is marked before the session can change it.
    bool? markedBefore;
    when(() => harness.sessionBloc.add(signOut)).thenAnswer(
      (_) => markedBefore = history.isUrlStateMarkedForReplace,
    );
    removal.complete(const Right(unit));
    await ShellHarness.settle(tester);

    verify(() => harness.sessionBloc.add(signOut)).called(1);
    expect(markedBefore, isTrue);
  });

  testWidgets('a slow token removal holds the sign-out 3 seconds at most', (
    tester,
  ) async {
    when(
      browser.deleteToken,
    ).thenAnswer((_) => Completer<Either<Failure, Unit>>().future);
    final navigation = await pumpApp(tester);

    navigation.add(const CoreNavigationEvent.loggedOut());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2900));
    verifyNever(() => harness.sessionBloc.add(signOut));
    await tester.pump(const Duration(milliseconds: 200));

    verify(() => harness.sessionBloc.add(signOut)).called(1);
  });

  testWidgets('a failing token removal does not block the sign-out', (
    tester,
  ) async {
    final navigation = await pumpApp(tester);
    final webPush = _MockWebPushBloc();
    when(webPush.unregisterBeforeSignOut).thenThrow(StateError('closed'));
    when(webPush.close).thenAnswer((_) async {});
    await sl.unregister<StaffWebPushBloc>();
    sl.registerSingleton<StaffWebPushBloc>(webPush);

    navigation.add(const CoreNavigationEvent.loggedOut());
    await ShellHarness.settle(tester);

    verify(webPush.unregisterBeforeSignOut).called(1);
    verify(() => harness.sessionBloc.add(signOut)).called(1);
  });

  testWidgets('a second logout command while the first waits is ignored', (
    tester,
  ) async {
    final removal = Completer<Either<Failure, Unit>>();
    when(browser.deleteToken).thenAnswer((_) => removal.future);
    final navigation = await pumpApp(tester);

    navigation.add(const CoreNavigationEvent.loggedOut());
    await ShellHarness.settle(tester);
    navigation.add(const CoreNavigationEvent.loggedOut());
    await ShellHarness.settle(tester);
    removal.complete(const Right(unit));
    await ShellHarness.settle(tester);

    verify(browser.deleteToken).called(1);
    verify(() => harness.sessionBloc.add(signOut)).called(1);

    // The next one signs out again.
    navigation.add(const CoreNavigationEvent.loggedOut());
    await ShellHarness.settle(tester);
    verify(() => harness.sessionBloc.add(signOut)).called(1);
  });

  testWidgets('a session the server ended keeps the push token', (
    tester,
  ) async {
    await pumpApp(tester);

    await harness.emit(
      tester,
      const StaffSessionState(
        status: StateStatus.success(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-moderator',
      ),
    );
    await tester.pump(StaffWebPushBloc.signOutWait);

    verifyNever(browser.deleteToken);
    verifyNever(() => harness.sessionBloc.add(signOut));
  });

  testWidgets('browser Back and Forward move inside the mounted shell', (
    tester,
  ) async {
    Future<void> wait() async {
      await tester.pump(const Duration(seconds: 1));
      await ShellHarness.settle(tester);
    }

    // The browser reports the address of the history entry it moved to.
    Future<void> browserGoesTo(String address) async {
      await tester.binding.handlePushRoute(address);
      await wait();
    }

    await pumpApp(tester);
    await tester.tap(find.text('Users'));
    await wait();
    await tester.tap(find.text('Phone').first);
    await wait();
    await tester.enterText(find.byType(EditableText), '+77010000002');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await wait();
    final list = tester.state(find.byType(EditableText));
    await tester.tap(find.text('Daniyar K.'));
    await wait();
    final profile = tester
        .widget<CoreNavigationListener>(find.byType(CoreNavigationListener))
        .router
        .currentUrl;

    await browserGoesTo('/home/users');

    // The same list, with its search, and no second session check.
    expect(tester.state(find.byType(EditableText)), same(list));
    expect(find.text('+77010000002'), findsOneWidget);
    expect(find.text('Daniyar K.'), findsOneWidget);
    verifyNever(() => harness.sessionBloc.add(check));

    await browserGoesTo(profile);
    expect(find.byType(EditableText), findsNothing);
    await browserGoesTo('/home/moderation');
    await browserGoesTo('/home/users');
    expect(find.text('+77010000002'), findsOneWidget);
    verifyNever(() => harness.sessionBloc.add(check));
  });
}
