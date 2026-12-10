import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/app_config/data/datasources/fake_app_config_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/compliance_ui.dart';

const _path = '/home/compliance/app-config';
const _listVersions = FakeAppConfigRemoteDataSource.listVersionsOp;
const _updateVersion = FakeAppConfigRemoteDataSource.updateVersionOp;
const _getMap = FakeAppConfigRemoteDataSource.getMapConfigOp;
const _updateMap = FakeAppConfigRemoteDataSource.updateMapConfigOp;

/// BRQ-01 S9, R15; BRQ-14 S3 step 4, R7 and decision 207-3: every role reads
/// the app versions and the map configuration; only super admin and admin
/// change them. Readers see the values in disabled fields.
const _writers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

List<ShownWhen<AdminStaffRole>> _matrix(AdminComplianceLocalizations l10n) => [
  ShownWhen(
    'the app versions',
    brq: 'BRQ-01 S9, R15; decision 207-3',
    when: const {...AdminStaffRole.values},
    finder: () => find.text(l10n.appVersionsTitle),
  ),
  ShownWhen(
    'the map configuration form',
    brq: 'BRQ-14 S3 step 4, R7; decision 207-3',
    when: const {...AdminStaffRole.values},
    finder: () => find.widgetWithText(KezinTextField, l10n.mapConfigTileUrl),
  ),
  ShownWhen(
    'an Edit button per platform (three platforms)',
    brq: 'BRQ-01 S9; decision 207-3',
    when: _writers,
    finder: () => pageButton(l10n.appVersionEdit),
  ),
  ShownWhen(
    'the Save map button',
    brq: 'BRQ-14 S3 step 4; decision 207-3',
    when: _writers,
    finder: () => pageButton(l10n.mapConfigSave),
  ),
];

Future<void> _openEdit(
  WidgetTester tester,
  AdminComplianceLocalizations l10n,
) async {
  await tester.tap(pageButton(l10n.appVersionEdit).first);
  await settleAdmin(tester);
}

void main() {
  for (final locale in complianceLocales) {
    final l10n = textsOf(locale);
    final code = locale.languageCode;
    for (final role in AdminStaffRole.values) {
      testWidgets('app configuration for $role in $code', (tester) async {
        await pumpComplianceScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );
        await tester.ensureVisible(find.text(l10n.mapConfigTitle));

        expect(find.byType(AdminNotAvailableState), findsNothing);
        expectShownWhen(_matrix(l10n), role);
        final edits = pageButton(l10n.appVersionEdit);
        expect(
          edits.evaluate().length,
          _writers.contains(role) ? 3 : 0,
          reason: 'one Edit per platform for a writer, none for a reader',
        );
        final fields = tester.widgetList<KezinTextField>(
          find.byType(KezinTextField),
        );
        expect(fields, isNotEmpty);
        expect(
          fields.every(
            (field) =>
                (field.availability == KezinFieldAvailability.disabled) !=
                _writers.contains(role),
          ),
          isTrue,
          reason: 'map fields are editable for a writer, disabled otherwise',
        );
        // BRQ-01 R15: raising the minimum makes the update mandatory.
        expect(find.text(l10n.appVersionsMandatoryTitle), findsOneWidget);
      });
    }
  }

  testWidgets('Save versions loads on the dialog button', (tester) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    await _openEdit(tester, l10n);

    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.appVersionSave),
      operation: _updateVersion,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.appVersionSave),
      operation: _updateVersion,
    );
  });

  testWidgets('the version dialog refuses bad input and cancels cleanly', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _path,
      locale: const Locale('ru'),
    );
    final l10n = textsOf(const Locale('ru'));
    await _openEdit(tester, l10n);

    await tester.enterText(
      find.widgetWithText(KezinTextField, l10n.appVersionLatest),
      'one',
    );
    await tester.tap(dialogButton(l10n.appVersionSave));
    await settleAdmin(tester);
    expect(find.text(l10n.appVersionFormatError), findsWidgets);
    expect(FakeCallControl.instance.calls(_updateVersion), 0);

    await tester.tap(dialogButton(l10n.legalCancel));
    await settleAdmin(tester);
    expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
    expect(FakeCallControl.instance.calls(_updateVersion), 0);
  });

  testWidgets('a minimum above the latest shows the server message', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    await _openEdit(tester, l10n);
    await tester.enterText(
      find.widgetWithText(KezinTextField, l10n.appVersionMinimum),
      '9.0.0',
    );
    await tester.tap(dialogButton(l10n.appVersionSave));
    await settleAdmin(tester);

    expect(find.text(l10n.appConfigErrorVersionOrder), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is KezinDialog), findsOneWidget);
  });

  testWidgets('Save map loads on its button and says it was saved', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    final save = pageButton(l10n.mapConfigSave);
    await tester.ensureVisible(save);
    await tester.pump();

    await expectActionLoadsOnItsButton(
      tester,
      button: save,
      operation: _updateMap,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    await tester.ensureVisible(save);
    await tester.pump();
    await expectActionLoadsOnItsButton(
      tester,
      button: save,
      operation: _updateMap,
    );
    expect(find.text(l10n.mapConfigSaved), findsOneWidget);
  });

  testWidgets('the map form refuses a bad zoom and a bad tile address', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    final save = pageButton(l10n.mapConfigSave);
    await tester.ensureVisible(save);
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(KezinTextField, l10n.mapConfigMinZoom),
      '99',
    );
    await tester.tap(save);
    await settleAdmin(tester);
    expect(find.text(l10n.mapConfigNumberError), findsWidgets);
    expect(FakeCallControl.instance.calls(_updateMap), 0);

    await tester.enterText(
      find.widgetWithText(KezinTextField, l10n.mapConfigMinZoom),
      '3',
    );
    await tester.enterText(
      find.widgetWithText(KezinTextField, l10n.mapConfigTileUrl),
      'https://tile.example/{z}/{x}/{y}.png?user={uid}',
    );
    await tester.ensureVisible(save);
    await tester.pump();
    await tester.tap(save);
    await settleAdmin(tester);
    expect(find.text(l10n.appConfigErrorTileUrl), findsOneWidget);
    // Decision 207-3: the client refuses it before any request.
    expect(FakeCallControl.instance.calls(_updateMap), 0);
  });

  testWidgets('first load shows progress in both sections', (tester) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.support,
      path: _path,
      prepare: (_) => FakeCallControl.instance
        ..hold(_listVersions)
        ..hold(_getMap),
    );
    final l10n = textsOf(const Locale('en'));
    expect(find.byType(KezinProgress), findsWidgets);

    FakeCallControl.instance
      ..release(_listVersions)
      ..release(_getMap);
    await settleAdmin(tester);
    expect(find.byType(KezinProgress), findsNothing);
    expect(find.text(l10n.appVersionsTitle), findsWidgets);
  });

  testWidgets('a failed part shows its error with a retry, the other stays', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      prepare: (_) => FakeCallControl.instance.failNext(_getMap),
    );
    final l10n = textsOf(const Locale('en'));

    expect(find.text(l10n.complianceErrorTitle), findsOneWidget);
    expect(pageButton(l10n.appVersionEdit), findsNWidgets(3));

    await tester.ensureVisible(find.text(l10n.complianceRetry));
    await tester.pump();
    await tester.tap(find.text(l10n.complianceRetry));
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsNothing);
    expect(FakeCallControl.instance.calls(_getMap), 2);
  });

  testWidgets('a 403 on both parts is the not-available state', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      prepare: (_) => FakeCallControl.instance
        ..failNext(_listVersions, statusCode: 403, errorCode: 'FORBIDDEN')
        ..failNext(_getMap, statusCode: 403, errorCode: 'FORBIDDEN'),
    );

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });
}
