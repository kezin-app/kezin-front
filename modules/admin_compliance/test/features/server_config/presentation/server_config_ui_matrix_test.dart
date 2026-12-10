import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/server_config/data/datasources/fake_server_config_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/compliance_ui.dart';

const _path = '/home/compliance/server-config';
const _listParameters = FakeServerConfigRemoteDataSource.listParametersOp;
const _updateParameter = FakeServerConfigRemoteDataSource.updateParameterOp;
const _listDays = FakeServerConfigRemoteDataSource.listCalendarDaysOp;
const _updateDay = FakeServerConfigRemoteDataSource.updateCalendarDayOp;

/// BRQ-04 A14; BRQ-13 R2, R3, AC2 and decision 207-4: every role reads the
/// server parameters and the working-day calendar; only super admin and
/// admin change them, a parameter with a reason.
const _writers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

List<ShownWhen<AdminStaffRole>> _parameters(
  AdminComplianceLocalizations l10n,
) => [
  ShownWhen(
    'the parameters table',
    brq: 'BRQ-04 A14; decision 207-4',
    when: const {...AdminStaffRole.values},
    finder: () => find.byType(KezinTable<ServerParameter>),
  ),
  ShownWhen(
    'the note that some events always stay in review',
    brq: 'BRQ-13 R3',
    when: const {...AdminStaffRole.values},
    finder: () => find.text(l10n.parametersReviewTitle),
  ),
  ShownWhen(
    'the Edit action of a parameter',
    brq: 'BRQ-04 A14; decision 207-4',
    when: _writers,
    finder: () => pageButton(l10n.appVersionEdit),
  ),
  ShownWhen(
    'the description for writers',
    brq: 'decision 207-4',
    when: _writers,
    finder: () => find.text(l10n.parametersDescription),
  ),
  ShownWhen(
    'the read-only description',
    brq: 'decision 207-4',
    when: const {AdminStaffRole.moderator, AdminStaffRole.support},
    finder: () => find.text(l10n.parametersDescriptionReadOnly),
  ),
];

List<ShownWhen<AdminStaffRole>> _calendar(AdminComplianceLocalizations l10n) =>
    [
      ShownWhen(
        'the calendar table',
        brq: 'BRQ-13 R2, AC2; decision 207-4',
        when: const {...AdminStaffRole.values},
        finder: () => find.byType(KezinTable<CalendarDay>),
      ),
      ShownWhen(
        'the Mark a day button',
        brq: 'BRQ-13 R2, AC2; decision 207-4',
        when: _writers,
        finder: () => pageButton(l10n.calendarMarkDay),
      ),
      ShownWhen(
        'the Edit action of a day',
        brq: 'BRQ-13 R2; decision 207-4',
        when: _writers,
        finder: () => pageButton(l10n.appVersionEdit),
      ),
    ];

Future<void> _openCalendar(
  WidgetTester tester,
  AdminComplianceLocalizations l10n,
) async {
  await tester.tap(find.text(l10n.serverConfigTabCalendar));
  await settleAdmin(tester);
}

void main() {
  for (final locale in complianceLocales) {
    final l10n = textsOf(locale);
    final code = locale.languageCode;
    for (final role in AdminStaffRole.values) {
      testWidgets('server configuration for $role in $code', (tester) async {
        await pumpComplianceScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );

        expect(find.byType(AdminNotAvailableState), findsNothing);
        expectShownWhen(_parameters(l10n), role);
        expect(
          pageButton(l10n.appVersionEdit).evaluate().length,
          _writers.contains(role) ? 3 : 0,
          reason: 'one Edit per seeded parameter for a writer',
        );

        await _openCalendar(tester, l10n);
        expectShownWhen(_calendar(l10n), role);
        // BRQ-13 R2: the calendar says deadlines are not computed here.
        expect(find.text(l10n.calendarAppliesTitle), findsOneWidget);
      });
    }
  }

  testWidgets('Save value loads on the dialog button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    await tester.tap(pageButton(l10n.appVersionEdit).first);
    await settleAdmin(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextArea, l10n.parameterReason),
      'Tuning for the pilot',
    );
    await tester.pump();

    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.parameterSave),
      operation: _updateParameter,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.parameterSave),
      operation: _updateParameter,
    );
    expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
  });

  testWidgets('a parameter needs a reason; cancel changes nothing', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _path,
      locale: const Locale('ru'),
    );
    final l10n = textsOf(const Locale('ru'));
    await tester.tap(pageButton(l10n.appVersionEdit).first);
    await settleAdmin(tester);

    await tester.tap(dialogButton(l10n.parameterSave));
    await settleAdmin(tester);
    expect(find.text(l10n.parameterReasonError), findsWidgets);
    expect(FakeCallControl.instance.calls(_updateParameter), 0);

    await tester.tap(dialogButton(l10n.legalCancel));
    await settleAdmin(tester);
    expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
    expect(FakeCallControl.instance.calls(_updateParameter), 0);
  });

  testWidgets('Save day loads on the dialog button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    await _openCalendar(tester, l10n);
    await tester.tap(pageButton(l10n.appVersionEdit).first);
    await settleAdmin(tester);

    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.calendarSave),
      operation: _updateDay,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.calendarSave),
      operation: _updateDay,
    );
  });

  testWidgets('Mark a day asks for a date; cancel changes nothing', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    await _openCalendar(tester, l10n);
    await tester.tap(pageButton(l10n.calendarMarkDay));
    await settleAdmin(tester);

    await tester.tap(dialogButton(l10n.calendarSave));
    await settleAdmin(tester);
    expect(find.text(l10n.calendarDayError), findsOneWidget);
    expect(FakeCallControl.instance.calls(_updateDay), 0);

    await tester.tap(dialogButton(l10n.legalCancel));
    await settleAdmin(tester);
    expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
    expect(FakeCallControl.instance.calls(_updateDay), 0);
  });

  testWidgets('parameters: first load, error with retry, reload failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.support,
      path: _path,
      prepare: (_) => FakeCallControl.instance
        ..hold(_listParameters)
        ..failNext(_listParameters),
    );
    final l10n = textsOf(const Locale('en'));
    final table = find.byType(KezinTable<ServerParameter>);
    expect(
      tester.widget<KezinTable<ServerParameter>>(table).loading,
      isTrue,
    );

    FakeCallControl.instance.release(_listParameters);
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsOneWidget);

    await tester.tap(find.text(l10n.complianceRetry));
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsNothing);
    expect(tester.widget<KezinTable<ServerParameter>>(table).rows, isNotEmpty);
  });

  testWidgets('a 403 on both views is the not-available state', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      prepare: (_) => FakeCallControl.instance
        ..failNext(_listParameters, statusCode: 403, errorCode: 'FORBIDDEN')
        ..failNext(_listDays, statusCode: 403, errorCode: 'FORBIDDEN'),
    );

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });
}
