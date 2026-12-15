import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/announce_legal_version_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/get_legal_version_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/publish_legal_version_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/update_legal_text_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version/legal_version_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_announce_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_publish_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_text_save_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_document_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/legal_fixtures.dart';
import '../../../helpers/log_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockGet extends Mock implements GetLegalVersionUseCase {}

class _MockSave extends Mock implements UpdateLegalTextUseCase {}

class _MockAnnounce extends Mock implements AnnounceLegalVersionUseCase {}

class _MockPublish extends Mock implements PublishLegalVersionUseCase {}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

Widget _withUnsaved(AdminUnsavedChanges? unsaved, Widget child) =>
    unsaved == null
    ? child
    : RepositoryProvider.value(value: unsaved, child: child);

void main() {
  late _MockGet get;
  late _MockSave save;
  late _MockAnnounce announce;
  late _MockPublish publish;

  setUpAll(() {
    registerFallbackValue(
      const LegalTextEdit(
        versionId: 'v',
        language: LegalLanguage.kk,
        title: '',
        summary: '',
        body: '',
      ),
    );
    registerFallbackValue(
      LegalAnnouncement(
        versionId: 'v',
        effectiveAt: fixtureNow,
        requiresReconsent: false,
      ),
    );
  });

  setUp(() {
    get = _MockGet();
    save = _MockSave();
    announce = _MockAnnounce();
    publish = _MockPublish();
    when(() => get(any())).thenAnswer((_) async => Right(legalDocument()));
    when(() => save(any())).thenAnswer((_) async => Right(legalDocument()));
    when(() => announce(any())).thenAnswer(
      (_) async => Right(
        legalDocument(
          version: legalVersion(status: LegalDocumentStatus.announced),
        ),
      ),
    );
    when(() => publish(any())).thenAnswer((_) async => Right(legalDocument()));
  });

  Future<void> pump(
    WidgetTester tester, {
    AdminUnsavedChanges? unsaved,
  }) async {
    final version = LegalVersionBloc(get);
    final saving = LegalTextSaveBloc(save);
    final announcing = LegalAnnounceBloc(announce);
    final publishing = LegalPublishBloc(publish);
    addTearDown(version.close);
    addTearDown(saving.close);
    addTearDown(announcing.close);
    addTearDown(publishing.close);
    await pumpCompliance(
      tester,
      _withUnsaved(
        unsaved,
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: version),
            BlocProvider.value(value: saving),
            BlocProvider.value(value: announcing),
            BlocProvider.value(value: publishing),
          ],
          child: const LegalDocumentView(),
        ),
      ),
    );
    version.add(const LegalVersionStartedEvent('version-1'));
    await settle(tester);
  }

  testWidgets('a draft shows its state, the authority note and the editor', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Terms of service 1.1'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Kazakh and Russian are authoritative'), findsOneWidget);
    expect(
      find.text('The English text is a courtesy translation.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(KezinTextField, 'Title'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Save text (KK)'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Announce'), findsOneWidget);
    // Not the first version of its type: no Publish now.
    expect(find.widgetWithText(KezinButton, 'Publish now'), findsNothing);
  });

  testWidgets('saves the text of one language', (tester) async {
    await pump(tester);
    await tester.tap(find.text('English (EN)'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Title'),
      'Terms',
    );
    await tester.enterText(
      find.widgetWithText(KezinTextArea, 'Short summary of the key terms'),
      'Key terms',
    );
    await tester.enterText(
      find.widgetWithText(KezinTextArea, 'Full text'),
      '# Terms',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save text (EN)'));
    await settle(tester);
    verify(
      () => save(
        const LegalTextEdit(
          versionId: 'version-1',
          language: LegalLanguage.en,
          title: 'Terms',
          summary: 'Key terms',
          body: '# Terms',
        ),
      ),
    ).called(1);
    expect(find.text('Text saved.'), findsOneWidget);
    // The page reads the version again after a save.
    verify(() => get('version-1')).called(2);
  });

  testWidgets('typed text stays with its language across the tabs', (
    tester,
  ) async {
    await pump(tester);
    final title = find.widgetWithText(KezinTextField, 'Title');
    String typed() => tester
        .widget<EditableText>(
          find.descendant(of: title, matching: find.byType(EditableText)),
        )
        .controller
        .text;
    await tester.enterText(title, 'Қазақша атауы');
    await tester.tap(find.text('English (EN)'));
    await settle(tester);
    await tester.enterText(title, 'English title');
    await tester.tap(find.text('Kazakh (KK)'));
    await settle(tester);
    expect(typed(), 'Қазақша атауы');
    await tester.tap(find.text('English (EN)'));
    await settle(tester);
    expect(typed(), 'English title');
    verifyNever(() => save(any()));
  });

  testWidgets('announcing over unsaved text asks first', (tester) async {
    final asked = <AdminLeaveKind>[];
    var discard = false;
    await pump(
      tester,
      unsaved: AdminUnsavedChanges(
        ask: (kind) async {
          asked.add(kind);
          return discard;
        },
      ),
    );
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Title'),
      'Typed',
    );

    await tester.tap(find.widgetWithText(KezinButton, 'Announce'));
    await settle(tester);

    expect(asked, [AdminLeaveKind.discard]);
    expect(find.byType(KezinDialog<bool>), findsNothing);

    discard = true;
    await tester.tap(find.widgetWithText(KezinButton, 'Announce'));
    await settle(tester);

    expect(find.byType(KezinDialog<bool>), findsOneWidget);
  });

  testWidgets('saved text is no longer unsaved', (tester) async {
    final unsaved = AdminUnsavedChanges(ask: (_) async => false);
    when(() => save(any())).thenAnswer(
      (_) async => Right(
        LegalDocument(
          version: legalVersion(),
          texts: [
            LegalDocumentText(
              documentId: 'doc-kk',
              language: LegalLanguage.kk,
              title: 'Terms',
              summary: 'Sum',
              body: 'Body',
              updatedAt: fixtureNow,
            ),
          ],
          canWrite: true,
        ),
      ),
    );
    await pump(tester, unsaved: unsaved);
    expect(unsaved.hasUnsaved, isFalse);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Title'),
      'Terms',
    );
    await tester.enterText(
      find.widgetWithText(KezinTextArea, 'Short summary of the key terms'),
      'Sum',
    );
    await tester.enterText(
      find.widgetWithText(KezinTextArea, 'Full text'),
      'Body',
    );
    expect(unsaved.hasUnsaved, isTrue);

    await tester.tap(find.widgetWithText(KezinButton, 'Save text (KK)'));
    await settle(tester);

    expect(unsaved.hasUnsaved, isFalse);
  });

  testWidgets('an empty field is marked and not sent', (tester) async {
    await pump(tester);
    await tester.tap(find.text('English (EN)'));
    await settle(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Save text (EN)'));
    await settle(tester);
    expect(find.text('This field is required.'), findsNWidgets(3));
    verifyNever(() => save(any()));
  });

  testWidgets('a failed save writes the server message', (tester) async {
    when(() => save(any())).thenAnswer(
      (_) async => Left(_failure(409, 'LEGAL_DOCUMENT_NOT_DRAFT')),
    );
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Save text (KK)'));
    await settle(tester);
    expect(
      find.text(
        'Only a draft can be changed. The page shows the current state.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('announcing asks for a date and shows the server message', (
    tester,
  ) async {
    when(() => announce(any())).thenAnswer(
      (_) async => Left(_failure(422, 'LEGAL_DOCUMENT_TEXTS_MISSING')),
    );
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Announce'));
    await settle(tester);
    expect(find.text('Announce Terms of service 1.1'), findsOneWidget);
    // No date yet: refused before any request.
    await tester.tap(find.widgetWithText(KezinButton, 'Announce').last);
    await settle(tester);
    expect(
      find.text('Choose a date at least 10 calendar days from now.'),
      findsOneWidget,
    );
    verifyNever(() => announce(any()));
    final later = DateTime.now().add(const Duration(days: 30));
    await tester.enterText(
      find.descendant(
        of: find.byType(KezinDateField),
        matching: find.byType(EditableText),
      ),
      '${later.day}.${later.month}.${later.year}',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Announce').last);
    await settle(tester);
    final sent =
        verify(() => announce(captureAny())).captured.single
            as LegalAnnouncement;
    expect(sent.versionId, 'version-1');
    expect(sent.effectiveAt, DateTime(later.year, later.month, later.day));
    expect(
      find.text('Write the Kazakh and Russian texts first.'),
      findsOneWidget,
    );
  });

  testWidgets('an announced version is closed and the page reloads', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Announce'));
    await settle(tester);
    final later = DateTime.now().add(const Duration(days: 30));
    await tester.enterText(
      find.descendant(
        of: find.byType(KezinDateField),
        matching: find.byType(EditableText),
      ),
      '${later.day}.${later.month}.${later.year}',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Announce').last);
    await settle(tester);
    expect(find.text('Announce Terms of service 1.1'), findsNothing);
    verify(() => get('version-1')).called(2);
  });

  testWidgets('Publish now is offered for a first version and asks first', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(legalDocument(canPublishNow: true)),
    );
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Publish now'));
    await settle(tester);
    expect(find.text('Publish Terms of service 1.1 now'), findsOneWidget);
    verifyNever(() => publish(any()));
    await tester.tap(find.widgetWithText(KezinButton, 'Publish now').last);
    await settle(tester);
    verify(() => publish('version-1')).called(1);
  });

  testWidgets('a role that cannot write reads the texts only', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(legalDocument(canWrite: false)),
    );
    await pump(tester);
    expect(find.byType(KezinTextField), findsNothing);
    expect(find.widgetWithText(KezinButton, 'Announce'), findsNothing);
    expect(find.widgetWithText(KezinButton, 'Save text (KK)'), findsNothing);
    expect(find.text('Title kk'), findsOneWidget);
    await tester.tap(find.text('English (EN)'));
    await settle(tester);
    expect(find.text('There is no text in this language yet.'), findsOneWidget);
  });

  testWidgets('an announced version is read-only even for a writer', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(
        legalDocument(
          version: legalVersion(status: LegalDocumentStatus.announced),
        ),
      ),
    );
    await pump(tester);
    expect(find.byType(KezinTextField), findsNothing);
    expect(find.widgetWithText(KezinButton, 'Announce'), findsNothing);
    expect(find.text('Announced'), findsWidgets);
  });

  // A malformed id is refused as invalid, an unknown one as missing.
  for (final (status, code) in [
    (404, 'LEGAL_DOCUMENT_NOT_FOUND'),
    (422, 'VALIDATION_FAILED'),
  ]) {
    testWidgets('$code offers the way back to the documents, no retry', (
      tester,
    ) async {
      when(() => get(any())).thenAnswer(
        (_) async => Left(_failure(status, code)),
      );
      await pump(tester);
      expect(find.text('Version not found'), findsOneWidget);
      expect(
        find.widgetWithText(KezinButton, 'Back to documents'),
        findsOneWidget,
      );
      expect(find.widgetWithText(KezinButton, 'Try again'), findsNothing);
    });
  }

  testWidgets('a draft with a missing authoritative text says so', (
    tester,
  ) async {
    when(() => get(any())).thenAnswer(
      (_) async => Right(legalDocument(texts: {LegalLanguage.kk})),
    );
    await pump(tester);
    expect(find.text('Texts are missing'), findsOneWidget);
  });
}
