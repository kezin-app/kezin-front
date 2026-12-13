import 'dart:async';

import 'package:admin_moderation/src/common/config/router/admin_moderation_router.dart';
import 'package:admin_moderation/src/features/case/presentation/screens/admin_case_screen.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_action_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_case_registration_remote_data_source.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/queue_ui_harness.dart';
import '../../support/case_ui_support.dart';

const _register = FakeCaseRegistrationRemoteDataSource.registerOp;
const _apply = FakeActionRemoteDataSource.createOp;
const _userId = '22222222-2222-2222-2222-222222222222';
final _path = AdminModerationPaths.userActionOf(_userId);

final _l10n = moderationL10n(const Locale('en'));

/// The users module owns the profile; a stand-in is enough here.
final _profileStandIn = NamedRouteDef(
  name: 'ProfileStandIn',
  path: 'users/profile/:userId',
  builder: (context, data) => const SizedBox.shrink(),
);

Finder _dialog() => find.byType(KezinDialog<bool>);

Finder _dialogButton(String label) => find.descendant(
  of: _dialog(),
  matching: find.widgetWithText(KezinButton, label),
);

/// Chooses a warning under rule P15 with a reason, without confirming it.
Future<void> _fillWarning(WidgetTester tester) async {
  await _choose(
    tester,
    find.byWidgetPredicate(
      (widget) =>
          widget is KezinSelectField &&
          widget.label == _l10n.caseActionTypeLabel,
    ),
    'Warn the user',
  );
  await _choose(
    tester,
    find.byWidgetPredicate(
      (widget) =>
          widget is KezinSelectField &&
          widget.label == _l10n.caseActionRuleLabel,
    ),
    'P15 · Spam',
  );
  await tester.enterText(
    find.descendant(
      of: find.descendant(of: _dialog(), matching: find.byType(KezinTextArea)),
      matching: find.byType(EditableText),
    ),
    'Spam in messages',
  );
  await tester.pump();
}

Future<void> _choose(WidgetTester tester, Finder field, String option) async {
  await tester.tap(
    find.descendant(of: field, matching: find.byType(Text)).last,
  );
  await settleAdmin(tester);
  await tester.ensureVisible(find.text(option).last);
  await settleAdmin(tester);
  await tester.tap(find.text(option).last);
  await settleAdmin(tester);
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.ensureVisible(_dialogButton(label));
  await tester.tap(_dialogButton(label));
  await settleAdmin(tester);
  await settleAdmin(tester);
}

void main() {
  // BRQ-13 S3 step 2, 4.2 (Support applies no action), 4.3, Q12, D-21: the
  // action step registers a staff case on the user only once an action is
  // confirmed; Support is refused without a request.
  for (final role in AdminStaffRole.values) {
    for (final locale in queueUiLocales) {
      testWidgets(
        'user action for ${role.name} in ${locale.languageCode}: opening it '
        'registers nothing',
        (tester) async {
          await pumpModerationScreen(
            tester,
            role: role,
            path: _path,
            locale: locale,
          );
          expect(FakeCallControl.instance.calls(_register), 0);
          expect(FakeCallControl.instance.calls(_apply), 0);
          final support = role == AdminStaffRole.support;
          expect(_dialog(), support ? findsNothing : findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('confirming registers one case, applies the action on it and '
      'opens the case', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.moderator,
      path: _path,
    );
    await _fillWarning(tester);
    await _press(tester, _l10n.caseActionSubmit);
    await settleAdmin(tester);

    expect(FakeCallControl.instance.calls(_register), 1);
    expect(FakeCallControl.instance.calls(_apply), 1);
    expect(_dialog(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelling leaves no case and returns to the profile', (
    tester,
  ) async {
    final router = await pumpModerationScreen(
      tester,
      role: AdminStaffRole.moderator,
      path: _path,
      extraRoutes: [_profileStandIn],
    );
    await _press(tester, _l10n.caseActionCancel);

    expect(FakeCallControl.instance.calls(_register), 0);
    expect(FakeCallControl.instance.calls(_apply), 0);
    expect(_dialog(), findsNothing);
    expect(router.openedPaths, [AdminUsersPaths.profileOf(_userId)]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'cancelling closes only the step, not a case left open under it',
    (
      tester,
    ) async {
      await pumpModerationScreen(
        tester,
        role: AdminStaffRole.moderator,
        path: AdminModerationPaths.caseOf(SeededCase.report),
        extraRoutes: [_profileStandIn],
      );
      final section = tester.element(find.byType(AdminCaseScreen)).router;
      unawaited(section.push(AdminUserActionRoute(userId: _userId)));
      await settleAdmin(tester);

      await _press(tester, _l10n.caseActionCancel);

      expect(_dialog(), findsNothing);
      expect(section.stack.map((page) => page.routeData.name), [
        AdminQueueRoute.name,
        AdminCaseRoute.name,
      ]);
    },
  );

  testWidgets('a failed registration keeps the dialog, and confirming again '
      'sends it again', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      beforePump: () => FakeCallControl.instance.failNext(_register),
    );
    await _fillWarning(tester);
    await _press(tester, _l10n.caseActionSubmit);
    expect(_dialog(), findsOneWidget);
    expect(FakeCallControl.instance.calls(_apply), 0);

    await _press(tester, _l10n.caseActionSubmit);
    await settleAdmin(tester);
    expect(FakeCallControl.instance.calls(_register), 2);
    expect(FakeCallControl.instance.calls(_apply), 1);
    expect(_dialog(), findsNothing);
  });

  testWidgets('a failed action is retried on the same case', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      beforePump: () => FakeCallControl.instance.failNext(_apply),
    );
    await _fillWarning(tester);
    await _press(tester, _l10n.caseActionSubmit);
    expect(_dialog(), findsOneWidget);

    await _press(tester, _l10n.caseActionSubmit);
    await settleAdmin(tester);
    expect(FakeCallControl.instance.calls(_register), 1);
    expect(FakeCallControl.instance.calls(_apply), 2);
    expect(_dialog(), findsNothing);
  });

  testWidgets('leaving after a failed action says the case was registered', (
    tester,
  ) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      beforePump: () => FakeCallControl.instance.failNext(_apply),
    );
    await _fillWarning(tester);
    await _press(tester, _l10n.caseActionSubmit);
    await _press(tester, _l10n.caseActionCancel);

    expect(FakeCallControl.instance.calls(_register), 1);
    expect(find.textContaining('was registered'), findsOneWidget);
  });
}
