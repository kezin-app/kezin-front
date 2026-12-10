import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_case_registration_remote_data_source.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/queue_ui_harness.dart';

const _register = FakeCaseRegistrationRemoteDataSource.registerOp;
const _list = FakeQueueRemoteDataSource.listOp;
const _targetId = '11111111-1111-1111-1111-111111111111';

final _l10n = moderationL10n(const Locale('en'));

Finder _dialog() => find.byWidgetPredicate((widget) => widget is KezinDialog);

Finder _dialogButton(String label) => find.descendant(
  of: _dialog(),
  matching: find.widgetWithText(KezinButton, label),
);

Finder _field(String label) => find.descendant(
  of: find.ancestor(
    of: find.text(label),
    matching: find.byType(KezinTextField),
  ),
  matching: find.byType(EditableText),
);

Future<void> _enter(WidgetTester tester, Finder target, String text) async {
  await tester.ensureVisible(target);
  await tester.enterText(target, text);
  await tester.pump();
}

Future<void> _chooseCategory(WidgetTester tester, String option) async {
  final select = find
      .descendant(
        of: find.byType(KezinSelectField<String>),
        matching: find.byType(Text),
      )
      .last;
  await tester.ensureVisible(select);
  await tester.pump();
  await tester.tap(select);
  await settleAdmin(tester);
  await tester.ensureVisible(find.textContaining(option).last);
  await settleAdmin(tester);
  await tester.tap(find.textContaining(option).last);
  await settleAdmin(tester);
}

Future<void> _fillStaffCase(WidgetTester tester) async {
  await tester.tap(find.text(_l10n.registerCaseKindStaff));
  await tester.pump();
  await _enter(tester, _field(_l10n.registerCaseTargetIdLabel), _targetId);
  await _chooseCategory(tester, 'R3');
  await _enter(
    tester,
    find.descendant(
      of: find.byType(KezinTextArea),
      matching: find.byType(EditableText),
    ),
    'A profile that looks like a minor.',
  );
}

Future<void> _openDialog(
  WidgetTester tester, {
  AdminStaffRole role = AdminStaffRole.moderator,
}) async {
  await pumpModerationScreen(tester, role: role, path: '/home/moderation');
  await tester.tap(
    find.widgetWithText(KezinButton, _l10n.queueRegisterCase),
  );
  await settleAdmin(tester);
}

void main() {
  for (final locale in queueUiLocales) {
    final l10n = moderationL10n(locale);
    // The two kinds of the registration form (BRQ-13 4.3, §5; D-21):
    // a guest complaint asks for the address and the receipt time, a
    // staff case has neither and says nobody gets a reply.
    testWidgets('the form per kind [${locale.languageCode}]', (tester) async {
      await pumpModerationScreen(
        tester,
        role: AdminStaffRole.admin,
        path: '/home/moderation',
        locale: locale,
      );
      await tester.tap(
        find.widgetWithText(KezinButton, l10n.queueRegisterCase),
      );
      await settleAdmin(tester);
      expect(find.text(l10n.registerCaseTitle), findsWidgets);
      expect(find.text(l10n.registerCaseEmailLabel), findsOneWidget);
      expect(find.text(l10n.registerCaseReceivedDateLabel), findsOneWidget);
      expect(find.text(l10n.registerCaseReceivedTimeLabel), findsOneWidget);
      expect(find.text(l10n.registerCaseStaffNote), findsNothing);
      await tester.tap(find.text(l10n.registerCaseKindStaff));
      await tester.pump();
      expect(find.text(l10n.registerCaseEmailLabel), findsNothing);
      expect(find.text(l10n.registerCaseReceivedDateLabel), findsNothing);
      expect(find.text(l10n.registerCaseStaffNote), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Support has no way to register a case', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.support,
      path: '/home/moderation',
    );
    expect(
      find.widgetWithText(KezinButton, _l10n.queueRegisterCase),
      findsNothing,
    );
    expect(FakeCallControl.instance.calls(_register), 0);
  });

  testWidgets('"Register": loading on its button, success', (tester) async {
    await _openDialog(tester);
    await _fillStaffCase(tester);
    await expectActionLoadsOnItsButton(
      tester,
      button: _dialogButton(_l10n.registerCaseSubmit),
      operation: _register,
    );
    expect(_dialog(), findsNothing);
    // A snackbar with the case number and the server's legal deadline.
    expect(find.textContaining('C-2026-0600'), findsWidgets);
    // The queue reloaded (the second list request).
    expect(FakeCallControl.instance.calls(_list), 2);
  });

  testWidgets('"Register": loading on its button, failure', (tester) async {
    await _openDialog(tester);
    await _fillStaffCase(tester);
    await expectActionLoadsOnItsButton(
      tester,
      button: _dialogButton(_l10n.registerCaseSubmit),
      operation: _register,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    expect(find.text(_l10n.registerCaseErrorTitle), findsOneWidget);
    expect(_dialog(), findsOneWidget);
  });

  testWidgets('an empty form is refused before any request', (tester) async {
    await _openDialog(tester);
    await tester.tap(_dialogButton(_l10n.registerCaseSubmit));
    await settleAdmin(tester);
    expect(find.text(_l10n.registerCaseErrorEmail), findsOneWidget);
    expect(find.text(_l10n.registerCaseErrorTargetId), findsOneWidget);
    expect(find.text(_l10n.registerCaseErrorCategory), findsOneWidget);
    expect(FakeCallControl.instance.calls(_register), 0);
  });

  testWidgets('cancel changes nothing', (tester) async {
    await _openDialog(tester);
    await _fillStaffCase(tester);
    await tester.tap(_dialogButton(_l10n.caseActionCancel));
    await settleAdmin(tester);
    expect(_dialog(), findsNothing);
    expect(FakeCallControl.instance.calls(_register), 0);
    expect(FakeCallControl.instance.calls(_list), 1);
  });

  testWidgets('an unknown target stays in the form on its field', (
    tester,
  ) async {
    await _openDialog(tester);
    await _fillStaffCase(tester);
    await _enter(
      tester,
      _field(_l10n.registerCaseTargetIdLabel),
      FakeCaseRegistrationRemoteDataSource.unknownTargetId,
    );
    await tester.tap(_dialogButton(_l10n.registerCaseSubmit));
    await settleAdmin(tester);
    expect(find.text(_l10n.registerCaseErrorTargetNotFound), findsOneWidget);
    expect(_dialog(), findsOneWidget);
  });

  testWidgets('the form has no switch: choices are radios and a select', (
    tester,
  ) async {
    await _openDialog(tester);
    expect(find.byType(Switch), findsNothing);
    expect(find.byType(KezinSwitch), findsNothing);
  });
}
