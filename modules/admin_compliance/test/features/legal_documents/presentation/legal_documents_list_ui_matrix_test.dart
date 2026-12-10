import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/extensions/legal_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/legal_documents/data/datasources/fake_legal_document_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/compliance_ui.dart';

const _path = '/home/compliance/legal-documents';
const _list = FakeLegalDocumentRemoteDataSource.listOp;
const _create = FakeLegalDocumentRemoteDataSource.createOp;

/// BRQ-14 S2, 4.6, 4.7 and decision 207-2: every role reads the versions of
/// the legal documents; only super admin and admin create a draft.
const _writers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

List<ShownWhen<AdminStaffRole>> _matrix(AdminComplianceLocalizations l10n) => [
  ShownWhen(
    'the versions table',
    brq: 'BRQ-14 S2, 4.6; decision 207-2',
    when: const {...AdminStaffRole.values},
    finder: () => find.byType(KezinTable<LegalDocumentVersion>),
  ),
  ShownWhen(
    'the New version button',
    brq: 'BRQ-14 S2; decision 207-2',
    when: _writers,
    finder: () => pageButton(l10n.legalNewVersion),
  ),
  ShownWhen(
    'the read-only description',
    brq: 'BRQ-13 4.2; decision 207-2',
    when: const {AdminStaffRole.moderator, AdminStaffRole.support},
    finder: () => find.text(l10n.legalDescriptionReadOnly),
  ),
  ShownWhen(
    'the description of who may change documents',
    brq: 'BRQ-13 4.2; decision 207-2',
    when: _writers,
    finder: () => find.text(l10n.legalDescription),
  ),
];

void main() {
  for (final locale in complianceLocales) {
    final l10n = textsOf(locale);
    final code = locale.languageCode;

    for (final role in AdminStaffRole.values) {
      testWidgets('legal documents for $role in $code', (tester) async {
        await pumpComplianceScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );

        expect(find.byType(AdminNotAvailableState), findsNothing);
        expectShownWhen(_matrix(l10n), role);
        // BRQ-14 4.6: a version shows its state, drafts and old ones included.
        for (final status in LegalDocumentStatus.values) {
          expect(
            find.text(status.label(l10n)),
            findsWidgets,
            reason: 'a $status version is listed',
          );
        }
      });
    }
  }

  testWidgets('the New version dialog creates a draft on its button', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    await tester.tap(pageButton(l10n.legalNewVersion));
    await settleAdmin(tester);
    await tester.tap(
      find
          .widgetWithText(
            KezinSelectField<LegalDocumentType>,
            l10n.legalFilterType,
          )
          .last,
    );
    await settleAdmin(tester);
    await tester.tap(
      find.text(LegalDocumentType.organizerTerms.label(l10n)).last,
    );
    await settleAdmin(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, l10n.legalCreateVersionLabel),
      '2.1',
    );
    await tester.pump();

    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.legalCreateAction),
      operation: _create,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    expect(
      find.text(l10n.legalErrorTitle),
      findsOneWidget,
      reason: 'the failure is written in the dialog',
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.legalCreateAction),
      operation: _create,
    );
  });

  testWidgets('the New version dialog checks its fields and cancels cleanly', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _path,
      locale: const Locale('ru'),
    );
    final l10n = textsOf(const Locale('ru'));
    await tester.tap(pageButton(l10n.legalNewVersion));
    await settleAdmin(tester);

    await tester.tap(dialogButton(l10n.legalCreateAction));
    await settleAdmin(tester);
    expect(find.text(l10n.legalCreateTypeError), findsOneWidget);
    expect(find.text(l10n.legalCreateVersionError), findsOneWidget);
    expect(FakeCallControl.instance.calls(_create), 0);

    await tester.tap(dialogButton(l10n.legalCancel));
    await settleAdmin(tester);
    expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
    expect(FakeCallControl.instance.calls(_create), 0);
  });

  testWidgets('first load, empty, error and reload failure', (tester) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.support,
      path: _path,
      prepare: (_) => FakeCallControl.instance
        ..hold(_list)
        ..failNext(_list),
    );
    final l10n = textsOf(const Locale('en'));
    final table = find.byType(KezinTable<LegalDocumentVersion>);
    expect(
      tester.widget<KezinTable<LegalDocumentVersion>>(table).loading,
      isTrue,
    );

    FakeCallControl.instance.release(_list);
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsOneWidget);

    await tester.tap(find.text(l10n.complianceRetry));
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsNothing);
    expect(
      tester.widget<KezinTable<LegalDocumentVersion>>(table).rows,
      isNotEmpty,
    );

    FakeCallControl.instance.failNext(_list);
    await tester.tap(find.text(l10n.complianceRefresh));
    await settleAdmin(tester);
    expect(
      tester.widget<KezinTable<LegalDocumentVersion>>(table).rows,
      isNotEmpty,
      reason: 'a failed reload keeps the versions',
    );
  });

  testWidgets('a 403 from the server is the not-available state', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      prepare: (_) => FakeCallControl.instance.failNext(
        _list,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      ),
    );

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });

  testWidgets('Refresh loads on its own button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.support,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    final refresh = pageButton(l10n.complianceRefresh);

    await expectActionLoadsOnItsButton(
      tester,
      button: refresh,
      operation: _list,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: refresh,
      operation: _list,
    );
  });
}
