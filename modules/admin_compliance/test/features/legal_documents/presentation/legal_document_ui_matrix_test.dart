import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/extensions/legal_labels_x.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_text_editor.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/legal_documents/data/datasources/fake_legal_document_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/compliance_ui.dart';

typedef _Case = (AdminStaffRole, _Version);

/// The seeded versions of the fake, one per state of BRQ-14 4.6.
enum _Version {
  draft(
    '70000000-0000-4000-8000-000000000003',
    LegalDocumentStatus.draft,
  ),
  firstDraft(
    FakeLegalDocumentRemoteDataSource.firstVersionId,
    LegalDocumentStatus.draft,
  ),
  emptyDraft(
    FakeLegalDocumentRemoteDataSource.emptyDraftId,
    LegalDocumentStatus.draft,
  ),
  announced(
    '70000000-0000-4000-8000-000000000008',
    LegalDocumentStatus.announced,
  ),
  effective(
    '70000000-0000-4000-8000-000000000001',
    LegalDocumentStatus.effective,
  ),
  superseded(
    '70000000-0000-4000-8000-000000000007',
    LegalDocumentStatus.superseded,
  );

  const _Version(this.id, this.status);

  final String id;
  final LegalDocumentStatus status;

  String get path => '/home/compliance/legal-documents/$id';
}

const _writers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};
const _drafts = {_Version.draft, _Version.firstDraft, _Version.emptyDraft};

Set<_Case> _cases(Set<AdminStaffRole> roles, Set<_Version> versions) => {
  for (final role in roles)
    for (final version in versions) (role, version),
};

const _announceId = FakeLegalDocumentRemoteDataSource.announceableId;

/// BRQ-14 S2, A3, 4.6 and decisions of 207-2: a draft is edited, announced
/// or, when no version of its type is effective, published at once; only by
/// super admin and admin. Every other role, and every version that is no
/// longer a draft, is read-only.
List<ShownWhen<_Case>> _matrix(AdminComplianceLocalizations l10n) => [
  ShownWhen(
    'the Announce button',
    brq: 'BRQ-14 S2, A3; decision 207-2',
    when: _cases(_writers, _drafts),
    finder: () => pageButton(l10n.legalAnnounceAction),
  ),
  ShownWhen(
    'the Publish now button',
    brq: 'BRQ-14 4.6, D-25; decision 207-2',
    when: _cases(_writers, {_Version.firstDraft, _Version.emptyDraft}),
    finder: () => pageButton(l10n.legalPublishAction),
  ),
  ShownWhen(
    'the text editor',
    brq: 'BRQ-14 S2 step 2; decision 207-2',
    when: _cases(_writers, _drafts),
    finder: () => find.byType(LegalTextEditor),
  ),
  ShownWhen(
    'the read-only text',
    brq: 'BRQ-14 S2; decision 207-2',
    when: {
      ..._cases(
        {AdminStaffRole.moderator, AdminStaffRole.support},
        {
          ..._drafts,
        },
      ),
      for (final role in AdminStaffRole.values)
        for (final version in _Version.values)
          if (!_drafts.contains(version)) (role, version),
    },
    finder: () => find.byType(LegalTextReader),
  ),
  ShownWhen(
    'the notice that texts are missing',
    brq: 'BRQ-14 A3 (KK and RU are authoritative)',
    when: _cases(_writers, {_Version.emptyDraft}),
    finder: () => find.text(l10n.legalTextsMissingTitle),
  ),
  ShownWhen(
    'the note that KK and RU are authoritative',
    brq: 'BRQ-14 S2, A3',
    when: _cases(AdminStaffRole.values.toSet(), _Version.values.toSet()),
    finder: () => find.text(l10n.legalAuthoritativeTitle),
  ),
];

Future<void> _openAnnounce(
  WidgetTester tester,
  AdminComplianceLocalizations l10n,
) async {
  await tester.tap(pageButton(l10n.legalAnnounceAction));
  await settleAdmin(tester);
}

Future<void> _typeAnnounceDate(WidgetTester tester) async {
  final later = DateTime.now().add(const Duration(days: 30));
  await tester.enterText(
    find.descendant(
      of: find.byType(KezinDateField),
      matching: find.byType(EditableText),
    ),
    '${later.day}.${later.month}.${later.year}',
  );
  await tester.pump();
}

void main() {
  for (final locale in complianceLocales) {
    final l10n = textsOf(locale);
    final code = locale.languageCode;
    for (final role in AdminStaffRole.values) {
      for (final version in _Version.values) {
        testWidgets(
          'legal document ${version.name} for $role in $code',
          (tester) async {
            await pumpComplianceScreen(
              tester,
              role: role,
              path: version.path,
              locale: locale,
            );

            expect(find.byType(AdminNotAvailableState), findsNothing);
            // BRQ-14 4.6: the state is shown as a label.
            expect(find.text(version.status.label(l10n)), findsWidgets);
            expectShownWhen(_matrix(l10n), (role, version));
          },
        );
      }
    }
  }

  testWidgets(
    'a draft of a type with an effective version cannot be published now',
    (
      tester,
    ) async {
      await pumpComplianceScreen(
        tester,
        role: AdminStaffRole.admin,
        path: _Version.draft.path,
      );
      final l10n = textsOf(const Locale('en'));

      expect(pageButton(l10n.legalPublishAction), findsNothing);
      expect(pageButton(l10n.legalAnnounceAction), findsOneWidget);
    },
  );

  testWidgets('Announce loads on the dialog button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _announceId.isEmpty ? '' : _Version.draft.path,
    );
    final l10n = textsOf(const Locale('en'));
    await _openAnnounce(tester, l10n);
    await _typeAnnounceDate(tester);

    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.legalAnnounceAction),
      operation: FakeLegalDocumentRemoteDataSource.announceOp,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    expect(find.text(l10n.legalErrorTitle), findsOneWidget);
    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.legalAnnounceAction),
      operation: FakeLegalDocumentRemoteDataSource.announceOp,
    );
    // The page reloads behind the dialog: no longer a draft.
    expect(pageButton(l10n.legalAnnounceAction), findsNothing);
    expect(find.text(LegalDocumentStatus.announced.label(l10n)), findsWidgets);
  });

  testWidgets('Announce asks for a date and cancel changes nothing', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _Version.draft.path,
      locale: const Locale('ru'),
    );
    final l10n = textsOf(const Locale('ru'));
    await _openAnnounce(tester, l10n);

    await tester.tap(dialogButton(l10n.legalAnnounceAction));
    await settleAdmin(tester);
    expect(find.text(l10n.legalAnnounceDateError), findsOneWidget);
    expect(
      FakeCallControl.instance.calls(
        FakeLegalDocumentRemoteDataSource.announceOp,
      ),
      0,
    );

    await tester.tap(dialogButton(l10n.legalCancel));
    await settleAdmin(tester);
    expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
    expect(
      FakeCallControl.instance.calls(
        FakeLegalDocumentRemoteDataSource.announceOp,
      ),
      0,
    );
    expect(find.text(LegalDocumentStatus.draft.label(l10n)), findsWidgets);
  });

  testWidgets('Publish now loads on the dialog button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _Version.firstDraft.path,
    );
    final l10n = textsOf(const Locale('en'));
    await tester.tap(pageButton(l10n.legalPublishAction));
    await settleAdmin(tester);

    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.legalPublishAction),
      operation: FakeLegalDocumentRemoteDataSource.publishOp,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.legalPublishAction),
      operation: FakeLegalDocumentRemoteDataSource.publishOp,
    );
    expect(pageButton(l10n.legalPublishAction), findsNothing);
    expect(find.text(LegalDocumentStatus.effective.label(l10n)), findsWidgets);
  });

  testWidgets('Publish now cancels without a request', (tester) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _Version.firstDraft.path,
    );
    final l10n = textsOf(const Locale('en'));
    await tester.tap(pageButton(l10n.legalPublishAction));
    await settleAdmin(tester);

    await tester.tap(dialogButton(l10n.legalCancel));
    await settleAdmin(tester);

    expect(
      FakeCallControl.instance.calls(
        FakeLegalDocumentRemoteDataSource.publishOp,
      ),
      0,
    );
    expect(find.text(LegalDocumentStatus.draft.label(l10n)), findsWidgets);
  });

  testWidgets('Save text loads on its button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _Version.draft.path,
    );
    final l10n = textsOf(const Locale('en'));
    final save = pageButton(l10n.legalTextSave('KK'));
    await tester.ensureVisible(save);
    await tester.pump();

    await expectActionLoadsOnItsButton(
      tester,
      button: save,
      operation: FakeLegalDocumentRemoteDataSource.updateTextOp,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    expect(find.text(l10n.legalErrorTitle), findsOneWidget);
    await tester.ensureVisible(save);
    await tester.pump();
    await expectActionLoadsOnItsButton(
      tester,
      button: save,
      operation: FakeLegalDocumentRemoteDataSource.updateTextOp,
    );
    expect(find.text(l10n.legalTextSaved), findsOneWidget);
  });

  testWidgets('an empty text is refused before any request', (tester) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _Version.emptyDraft.path,
    );
    final l10n = textsOf(const Locale('en'));

    await tester.ensureVisible(pageButton(l10n.legalTextSave('KK')));
    await tester.pump();
    await tester.tap(pageButton(l10n.legalTextSave('KK')));
    await settleAdmin(tester);

    expect(find.text(l10n.legalTextRequired), findsWidgets);
    expect(
      FakeCallControl.instance.calls(
        FakeLegalDocumentRemoteDataSource.updateTextOp,
      ),
      0,
    );
  });

  testWidgets('an unknown version says so and offers the way back', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: '/home/compliance/legal-documents/70000000-0000-4000-8000-0000000fffff',
    );
    final l10n = textsOf(const Locale('en'));

    expect(find.text(l10n.legalNotFoundTitle), findsOneWidget);
    expect(pageButton(l10n.legalNotFoundBack), findsOneWidget);
    expect(pageButton(l10n.complianceRetry), findsNothing);
    expect(find.byType(LegalTextEditor), findsNothing);

    await tester.tap(pageButton(l10n.legalNotFoundBack));
    await settleAdmin(tester);

    // Nothing was opened before it: the list takes its place.
    expect(find.text(l10n.legalDescription), findsOneWidget);
  });

  testWidgets('first load shows progress, then the version', (tester) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.support,
      path: _Version.effective.path,
      prepare: (_) => FakeCallControl.instance.hold(
        FakeLegalDocumentRemoteDataSource.getOp,
      ),
    );
    final l10n = textsOf(const Locale('en'));
    expect(find.byType(KezinProgress), findsOneWidget);
    expect(find.text(l10n.legalAuthoritativeTitle), findsNothing);

    FakeCallControl.instance.release(FakeLegalDocumentRemoteDataSource.getOp);
    await settleAdmin(tester);
    expect(find.byType(KezinProgress), findsNothing);
    expect(find.text(l10n.legalAuthoritativeTitle), findsOneWidget);
  });
}
