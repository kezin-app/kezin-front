import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _types = [
  KezinSelectOption(value: 'warn', label: 'Warn'),
  KezinSelectOption(value: 'suspend', label: 'Suspend'),
];

const _rules = [KezinSelectOption(value: 'P6', label: 'P6 · Fraud')];

void main() {
  usePackageAssets();

  late TextEditingController reason;
  late TextEditingController days;

  setUp(() {
    reason = TextEditingController();
    days = TextEditingController();
  });

  tearDown(() {
    reason.dispose();
    days.dispose();
  });

  KezinModerationActionForm<String> form({
    String? type,
    ValueChanged<String?>? onTypeChanged,
    String? ruleError,
    String? reasonError,
    String? errorMessage,
    String? notice,
    KezinActionFollowUp? followUp,
    KezinActionFlag? flag,
    bool busy = false,
    bool withDuration = false,
  }) => KezinModerationActionForm<String>(
    typeLabel: 'Action',
    typeOptions: _types,
    type: type,
    onTypeChanged: onTypeChanged,
    ruleLabel: 'Rule',
    ruleOptions: _rules,
    rule: null,
    onRuleChanged: (_) {},
    ruleError: ruleError,
    reasonLabel: 'Reason',
    reasonController: reason,
    reasonError: reasonError,
    duration: withDuration
        ? KezinActionTextInput(
            label: 'Days',
            controller: days,
            digitsOnly: true,
          )
        : null,
    followUp: followUp,
    flag: flag,
    notice: notice,
    noticeTitle: notice == null ? null : 'Note',
    errorMessage: errorMessage,
    busy: busy,
  );

  group('KezinModerationActionForm', () {
    testWidgets('shows the type, rule and reason fields with their errors', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        form(
          type: 'warn',
          ruleError: 'Choose a rule',
          reasonError: 'Write the reason',
        ),
      );
      expect(find.text('Action'), findsWidgets);
      expect(find.text('Rule'), findsWidgets);
      expect(find.text('Reason'), findsWidgets);
      expect(find.text('Choose a rule'), findsOneWidget);
      expect(find.text('Write the reason'), findsOneWidget);
      expect(find.text('Days'), findsNothing);
    });

    testWidgets('a duration field takes digits only', (tester) async {
      await pumpProduct(tester, form(type: 'suspend', withDuration: true));
      expect(find.text('Days'), findsWidgets);
      await tester.enterText(find.byType(KezinTextField), '1a2');
      expect(days.text, '12');
    });

    testWidgets('shows the notice and the server error', (tester) async {
      await pumpProduct(
        tester,
        form(
          type: 'warn',
          notice: 'Takes effect after 24 hours',
          errorMessage: 'The action was not applied',
        ),
      );
      expect(find.text('Takes effect after 24 hours'), findsOneWidget);
      expect(find.text('The action was not applied'), findsOneWidget);
    });

    testWidgets('the follow-up checkbox reveals its duration', (tester) async {
      var ticked = false;
      final followDays = TextEditingController();
      addTearDown(followDays.dispose);
      Widget build() => form(
        type: 'warn',
        followUp: KezinActionFollowUp(
          label: 'Also suspend the owner',
          value: ticked,
          onChanged: (value) => ticked = value,
          duration: KezinActionTextInput(
            label: 'Suspension days',
            controller: followDays,
            digitsOnly: true,
          ),
        ),
      );
      await pumpProduct(tester, build());
      expect(find.text('Suspension days'), findsNothing);
      ticked = true;
      await pumpProduct(tester, build());
      expect(find.text('Suspension days'), findsWidgets);
    });

    testWidgets('the flag shows a checkbox that reports a tap', (tester) async {
      bool? changed;
      await pumpProduct(
        tester,
        form(
          type: 'suspend',
          flag: KezinActionFlag(
            label: 'Suspected minor',
            helperText: 'Starts a 7-day age check',
            value: false,
            onChanged: (value) => changed = value,
          ),
        ),
      );
      expect(find.text('Suspected minor'), findsOneWidget);
      expect(find.text('Starts a 7-day age check'), findsOneWidget);
      await tester.tap(find.byType(KezinCheckbox));
      expect(changed, isTrue);
    });

    testWidgets('a fixed type is read-only and busy disables the fields', (
      tester,
    ) async {
      await pumpProduct(tester, form(type: 'warn', busy: true));
      final select = tester.widget<KezinSelectField<String>>(
        find.byType(KezinSelectField<String>).first,
      );
      expect(select.availability, KezinFieldAvailability.readOnly);
      final area = tester.widget<KezinTextArea>(find.byType(KezinTextArea));
      expect(area.availability, KezinFieldAvailability.disabled);
    });
  });
}
