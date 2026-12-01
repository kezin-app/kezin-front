import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/create_legal_version_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/list_legal_versions_use_case.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_version_create_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_versions/legal_versions_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_versions_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/legal_fixtures.dart';
import '../../../helpers/log_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockList extends Mock implements ListLegalVersionsUseCase {}

class _MockCreate extends Mock implements CreateLegalVersionUseCase {}

void main() {
  late _MockList list;
  late _MockCreate create;

  setUpAll(() {
    registerFallbackValue(const ListLegalVersionsParams());
    registerFallbackValue(
      const LegalVersionDraft(
        type: LegalDocumentType.termsOfService,
        version: '1.0',
        requiresReconsent: false,
      ),
    );
  });

  setUp(() {
    list = _MockList();
    create = _MockCreate();
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        legalPage([
          legalVersion(),
          legalVersion(
            id: 'v2',
            type: LegalDocumentType.privacyPolicy,
            version: '1.0',
            status: LegalDocumentStatus.effective,
            languages: LegalLanguage.values.toSet(),
            effectiveAt: fixtureNow,
            reconsent: true,
          ),
          legalVersion(
            id: 'v3',
            type: LegalDocumentType.communityRules,
            version: '2.0',
            status: LegalDocumentStatus.announced,
          ),
        ]),
      ),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    final versions = LegalVersionsBloc(list);
    final creating = LegalVersionCreateBloc(create);
    addTearDown(versions.close);
    addTearDown(creating.close);
    await pumpCompliance(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: versions),
          BlocProvider.value(value: creating),
        ],
        child: const LegalVersionsView(),
      ),
    );
    versions.add(const LegalVersionsStartedEvent());
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists type, version, state, effective date and consent', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Terms of service'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Community rules'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Announced'), findsOneWidget);
    expect(find.text('Effective'), findsWidgets);
    expect(find.text('Users are asked'), findsOneWidget);
    expect(find.text('KK RU'), findsNWidgets(2));
    expect(find.text('KK RU EN'), findsOneWidget);
  });

  testWidgets('an admin sees New version, support does not', (tester) async {
    await pump(tester);
    expect(find.widgetWithText(KezinButton, 'New version'), findsOneWidget);
  });

  testWidgets('support reads without New version', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(legalPage([legalVersion()], canWrite: false)),
    );
    await pump(tester);
    expect(find.widgetWithText(KezinButton, 'New version'), findsNothing);
    expect(find.textContaining('cannot change them'), findsOneWidget);
  });

  testWidgets('the type filter asks for that type', (tester) async {
    await pump(tester);
    await tester.tap(
      find
          .widgetWithText(KezinSelectField<LegalDocumentType>, 'Document')
          .first,
    );
    await settle(tester);
    await tester.tap(find.text('Privacy policy').last);
    await settle(tester);
    final last =
        verify(() => list(captureAny())).captured.last
            as ListLegalVersionsParams;
    expect(last.filter.type, LegalDocumentType.privacyPolicy);
  });

  testWidgets('the create dialog refuses a version that is not major.minor', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'New version'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Version'),
      'one',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Create draft'));
    await settle(tester);
    expect(
      find.text('Enter the version as two numbers, for example 1.1.'),
      findsOneWidget,
    );
    expect(find.text('Choose a document.'), findsOneWidget);
    verifyNever(() => create(any()));
  });

  testWidgets('the create dialog shows the server message and stays open', (
    tester,
  ) async {
    when(() => create(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 422,
          errorCode: 'LEGAL_DOCUMENT_VERSION_NOT_INCREASING',
          details: FailureDetails(statusCode: 422),
        ),
      ),
    );
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'New version'));
    await settle(tester);
    await tester.tap(
      find.widgetWithText(KezinSelectField<LegalDocumentType>, 'Document').last,
    );
    await settle(tester);
    await tester.tap(find.text('Privacy policy').last);
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Version'),
      '0.5',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Create draft'));
    await settle(tester);
    verify(
      () => create(
        const LegalVersionDraft(
          type: LegalDocumentType.privacyPolicy,
          version: '0.5',
          requiresReconsent: false,
        ),
      ),
    ).called(1);
    expect(
      find.text(
        'The version must be greater than every existing version of '
        'the document.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(KezinButton, 'Create draft'), findsOneWidget);
  });

  testWidgets('a 403 shows the not available state', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: FailureDetails(statusCode: 403),
        ),
      ),
    );
    await pump(tester);
    expect(find.byType(KezinStateView), findsOneWidget);
  });

  testWidgets('the empty state', (tester) async {
    when(() => list(any())).thenAnswer((_) async => Right(legalPage([])));
    await pump(tester);
    expect(find.text('No versions yet'), findsOneWidget);
  });
}
