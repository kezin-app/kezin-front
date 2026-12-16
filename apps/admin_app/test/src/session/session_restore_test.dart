import 'dart:async';

import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';
import '../../support/shell_harness.dart';

/// What the shell keeps while the server has ended the session: the
/// section and the sidebar layout the staff member chose.
const _placesDescription =
    'The catalog of popular places that Organizers pick for their events.';

void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  final admin = staffOf(AdminStaffRole.admin);
  final moderator = staffOf(AdminStaffRole.moderator);

  bool? collapsed(WidgetTester tester) =>
      tester.widget<KezinSidebar>(find.byType(KezinSidebar)).collapsed;

  /// Signs in as [admin], opens Places and collapses the sidebar.
  Future<void> openPlacesCollapsed(WidgetTester tester) async {
    await harness.pump(tester);
    await harness.signIn(tester, AdminStaffRole.admin);
    await tester.tap(find.text('Places'));
    await ShellHarness.settle(tester);
    await tester.tap(find.bySemanticsLabel('Collapse menu'));
    await ShellHarness.settle(tester);
    expect(find.text(_placesDescription), findsOneWidget);
    expect(collapsed(tester), isTrue);
  }

  Future<void> endSessionAndSignIn(
    WidgetTester tester,
    StaffMember signedIn,
  ) async {
    await harness.emit(
      tester,
      const StaffSessionState(
        status: StateStatus.success(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
    );
    // The sign-in screen covers the kept shell.
    expect(find.byType(KezinPasswordField), findsOneWidget);

    await harness.emit(
      tester,
      const StaffSessionState(
        status: StateStatus.loading(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
    );
    await harness.emit(
      tester,
      StaffSessionState(staff: signedIn, status: const StateStatus.success()),
    );
    expect(find.byType(KezinPasswordField), findsNothing);
  }

  testWidgets('signing in again after an idle end restores the screen', (
    tester,
  ) async {
    await openPlacesCollapsed(tester);

    await endSessionAndSignIn(tester, admin);

    expect(find.text(_placesDescription), findsOneWidget);
    expect(collapsed(tester), isTrue);
  });

  Future<void> openDialogWithText(WidgetTester tester) async {
    unawaited(
      KezinDialog.show<void>(
        tester.element(find.text(_placesDescription)),
        builder: (_) => const KezinDialog<void>(
          title: 'Draft',
          child: KezinTextField(label: 'Reason'),
        ),
      ),
    );
    await ShellHarness.settle(tester);
    await tester.enterText(find.byType(EditableText), 'Half written');
    await ShellHarness.settle(tester);
  }

  testWidgets('sign-in covers an open dialog, which keeps its text', (
    tester,
  ) async {
    await openPlacesCollapsed(tester);
    await openDialogWithText(tester);

    await harness.emit(
      tester,
      const StaffSessionState(
        status: StateStatus.success(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
    );

    expect(find.text('Half written'), findsNothing);
    // The sign-in fields take the input.
    await tester.enterText(
      find.byType(EditableText).first,
      'admin@example.test',
    );
    await harness.emit(
      tester,
      StaffSessionState(staff: admin, status: const StateStatus.success()),
    );

    expect(find.byType(KezinPasswordField), findsNothing);
    expect(find.text('Half written'), findsOneWidget);
  });

  testWidgets('another staff member does not get the open dialog', (
    tester,
  ) async {
    await openPlacesCollapsed(tester);
    await openDialogWithText(tester);

    await endSessionAndSignIn(tester, moderator);

    expect(find.byType(KezinDialog), findsNothing);
  });

  testWidgets('another staff member signing in gets a fresh shell', (
    tester,
  ) async {
    await openPlacesCollapsed(tester);

    await endSessionAndSignIn(tester, moderator);

    expect(collapsed(tester), isNull);
  });

  testWidgets('a sign-out drops the shell', (tester) async {
    await openPlacesCollapsed(tester);

    await harness.emit(
      tester,
      const StaffSessionState(status: StateStatus.success()),
    );
    expect(find.byType(KezinPasswordField), findsOneWidget);
    await harness.emit(
      tester,
      StaffSessionState(staff: admin, status: const StateStatus.success()),
    );

    expect(collapsed(tester), isNull);
  });
}
