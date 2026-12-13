import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:admin_moderation/src/features/case/domain/entities/recorded_police_report.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/record_police_report_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_age_check/case_age_check_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_assignment/case_assignment_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_reply/case_reply_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_triage/case_triage_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/police_report/police_report_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/reply_templates/reply_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

import '../../../../helpers/age_check_fixtures.dart';
import '../../../../helpers/case_action_fixtures.dart';
import '../../../../helpers/case_fixtures.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockGet extends Mock implements GetCaseUseCase {}

class _MockAssign extends Mock implements AssignCaseUseCase {}

class _MockList extends Mock implements ListCasesUseCase {}

class _MockTriage extends Mock implements TriageCaseUseCase {}

class _MockApply extends Mock implements ApplyActionUseCase {}

class _MockReply extends Mock implements ReplyToCaseUseCase {}

class _MockTemplates extends Mock implements ListReplyTemplatesUseCase {}

class _MockRecord extends Mock implements RecordPoliceReportUseCase {}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

final _reportedAt = DateTime.utc(2026, 11, 20, 9, 30);

PoliceReport _report({String reference = 'KUI-2026-4471', String? note}) =>
    PoliceReport(
      id: 'report-1',
      caseId: 'case-1',
      reference: reference,
      reportedAt: _reportedAt,
      note: note,
      recordedBy: moderatorRef,
      recordedAt: fixtureNow,
    );

void main() {
  late _MockGet getCase;
  late _MockRecord record;

  setUpAll(() {
    registerFallbackValue(ReportCaseKind.report);
    registerFallbackValue(const GetCaseParams('x'));
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const ListCasesParams(query: CaseListQuery.group('x')),
    );
    registerFallbackValue(
      PoliceReportRequest(
        caseId: 'x',
        reference: 'x',
        reportedAt: DateTime.utc(2026),
      ),
    );
  });

  setUp(() async {
    getCase = _MockGet();
    record = _MockRecord();
    final list = _MockList();
    when(
      () => list(any()),
    ).thenAnswer((_) async => Right(caseListPage(const [])));
    await sl.reset();
    sl.registerFactory<PoliceReportBloc>(() => PoliceReportBloc(record));
    sl.registerFactory<CaseListBloc>(
      () => CaseListBloc(list, now: () => fixtureNow),
    );
  });

  tearDown(sl.reset);

  Future<void> pump(WidgetTester tester, OpenedCase opened) async {
    when(() => getCase(any())).thenAnswer((_) async => Right(opened));
    tester.view.physicalSize = const Size(1500, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = CaseBloc(getCase, now: () => fixtureNow)
      ..add(const CaseStartedEvent('case-1'));
    addTearDown(bloc.close);
    final assignment = CaseAssignmentBloc(_MockAssign());
    addTearDown(assignment.close);
    final triage = CaseTriageBloc(_MockTriage());
    addTearDown(triage.close);
    final action = caseActionBloc(_MockApply());
    addTearDown(action.close);
    final reply = CaseReplyBloc(_MockReply());
    addTearDown(reply.close);
    final templates = _MockTemplates();
    when(() => templates(any())).thenAnswer((_) async => const Right([]));
    final templatesBloc = ReplyTemplatesBloc(templates);
    addTearDown(templatesBloc.close);
    final ageCheck = CaseAgeCheckBloc(MockResolveAgeCheck());
    addTearDown(ageCheck.close);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: AdminPathOpener((_) {}),
        child: MaterialApp(
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AdminModerationLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: AdminModerationLocalizations.supportedLocales,
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: bloc),
                BlocProvider.value(value: assignment),
                BlocProvider.value(value: triage),
                BlocProvider.value(value: action),
                BlocProvider.value(value: reply),
                BlocProvider.value(value: templatesBloc),
                BlocProvider.value(value: ageCheck),
              ],
              child: const CaseView(),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(KezinDialog<RecordedPoliceReport>),
    matching: find.widgetWithText(KezinButton, label),
  );

  Future<void> openDialog(WidgetTester tester) async {
    await tester.tap(find.text('Record police report'));
    await _settle(tester);
  }

  Future<void> typeReference(WidgetTester tester, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.descendant(
          of: find.byType(KezinDialog<RecordedPoliceReport>),
          matching: find.byType(KezinTextField),
        ),
        matching: find.byType(EditableText),
      ),
      text,
    );
    await _settle(tester);
  }

  group('police reports of a case', () {
    testWidgets('a case without a record says so and offers to record', (
      tester,
    ) async {
      await pump(tester, openedCase(caseDetail()));

      expect(find.text('Police report'), findsWidgets);
      expect(
        find.text('No police report is recorded for this case.'),
        findsOneWidget,
      );
      expect(find.text('Record police report'), findsOneWidget);
    });

    testWidgets('a record shows its reference, time, note and who kept it', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(
          caseDetail(
            policeReports: [_report(note: 'Called the duty officer.')],
          ),
        ),
      );

      expect(find.text('Report KUI-2026-4471'), findsOneWidget);
      expect(find.textContaining('Reported to the police'), findsOneWidget);
      expect(find.text('Note: Called the duty officer.'), findsOneWidget);
      expect(find.text('Records cannot be edited or deleted.'), findsOneWidget);
      // R6: nothing to edit or delete.
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('Support reads the records and gets no button', (tester) async {
      await pump(
        tester,
        openedCase(caseDetail(policeReports: [_report()]), canAct: false),
      );

      expect(find.text('Report KUI-2026-4471'), findsOneWidget);
      expect(find.text('Record police report'), findsNothing);
    });
  });

  group('recording a police report', () {
    testWidgets('the reference is sent and the case shows the record', (
      tester,
    ) async {
      final report = _report(note: 'Called the duty officer.');
      when(() => record(any())).thenAnswer(
        (_) async => Right(
          RecordedPoliceReport(
            report: report,
            detail: caseDetail(policeReports: [report]),
          ),
        ),
      );
      await pump(tester, openedCase(caseDetail()));
      await openDialog(tester);
      await typeReference(tester, '  KUI-2026-4471  ');
      await tester.tap(dialogButton('Record report'));
      await _settle(tester);

      final sent =
          verify(() => record(captureAny())).captured.single
              as PoliceReportRequest;
      expect(sent.caseId, 'case-1');
      expect(sent.reference.trim(), 'KUI-2026-4471');
      expect(sent.reportedAt.isUtc, isTrue);
      expect(find.byType(KezinDialog<RecordedPoliceReport>), findsNothing);
      expect(find.text('Report KUI-2026-4471'), findsOneWidget);
      expect(find.text('Police report recorded.'), findsOneWidget);
    });

    testWidgets('a blank reference is refused on its field, with no request', (
      tester,
    ) async {
      await pump(tester, openedCase(caseDetail()));
      await openDialog(tester);
      await tester.tap(dialogButton('Record report'));
      await _settle(tester);

      verifyNever(() => record(any()));
      expect(
        find.text('Enter the reference, up to 200 characters.'),
        findsOneWidget,
      );
      expect(find.byType(KezinDialog<RecordedPoliceReport>), findsOneWidget);
    });

    testWidgets('a failure stays in the dialog', (tester) async {
      when(() => record(any())).thenAnswer(
        (_) async => Left(_failure(404, 'REPORT_CASE_NOT_FOUND')),
      );
      await pump(tester, openedCase(caseDetail()));
      await openDialog(tester);
      await typeReference(tester, 'KUI-1');
      await tester.tap(dialogButton('Record report'));
      await _settle(tester);

      expect(find.byType(KezinDialog<RecordedPoliceReport>), findsOneWidget);
      expect(find.text('The report was not recorded'), findsOneWidget);
      expect(find.text('This case was not found.'), findsOneWidget);
    });

    testWidgets('a forbidden role reads its message in the dialog', (
      tester,
    ) async {
      when(() => record(any())).thenAnswer(
        (_) async => Left(_failure(403, 'FORBIDDEN')),
      );
      await pump(tester, openedCase(caseDetail()));
      await openDialog(tester);
      await typeReference(tester, 'KUI-1');
      await tester.tap(dialogButton('Record report'));
      await _settle(tester);

      expect(
        find.text('Your role cannot record police reports.'),
        findsOneWidget,
      );
    });
  });
}
