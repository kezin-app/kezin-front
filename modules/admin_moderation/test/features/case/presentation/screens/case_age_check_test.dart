import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/age_check_resolution.dart';
import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_age_check/case_age_check_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_assignment/case_assignment_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_reply/case_reply_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_triage/case_triage_bloc.dart';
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

final _dueAt = DateTime.utc(2026, 12, 4, 10);

CaseAction _suspension({
  AgeCheckOutcome? outcome,
  CaseActionStatus status = CaseActionStatus.active,
  bool suspectedMinor = true,
}) => caseAction(
  id: 'suspension-1',
  type: CaseActionType.suspend,
  status: status,
  targetType: ReportTargetType.user,
  isSuspectedMinor: suspectedMinor,
  ageCheckDueAt: suspectedMinor ? _dueAt : null,
  ageCheckOutcome: outcome,
  ruleCode: 'P15',
  reason: 'Looks under 18',
);

CaseDetail _case(List<CaseAction> actions) => caseDetail(
  status: ReportCaseStatus.triaged,
  severity: ReportSeverity.s1,
  actions: actions,
  targetType: ReportTargetType.user,
);

void main() {
  late _MockGet getCase;
  late MockResolveAgeCheck resolve;

  setUpAll(() {
    registerFallbackValue(ReportCaseKind.report);
    registerFallbackValue(const GetCaseParams('x'));
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const ListCasesParams(query: CaseListQuery.group('x')),
    );
    registerFallbackValue(
      const AgeCheckRequest(
        caseId: 'x',
        actionId: 'x',
        resolution: AgeCheckResolution.refuted,
        ruleCode: 'P15',
        reason: 'x',
      ),
    );
  });

  setUp(() async {
    getCase = _MockGet();
    resolve = MockResolveAgeCheck();
    final list = _MockList();
    when(
      () => list(any()),
    ).thenAnswer((_) async => Right(caseListPage(const [])));
    await sl.reset();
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
    final ageCheck = CaseAgeCheckBloc(resolve);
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

  Future<void> choose(WidgetTester tester, Finder field, String option) async {
    await tester.tap(
      find.descendant(of: field, matching: find.byType(Text)).last,
    );
    await _settle(tester);
    await tester.ensureVisible(find.text(option).last);
    await _settle(tester);
    await tester.tap(find.text(option).last);
    await _settle(tester);
  }

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.widgetWithText(KezinButton, label),
  );

  Future<void> fillAndSubmit(
    WidgetTester tester, {
    required String outcome,
  }) async {
    await tester.tap(find.text('Record age check'));
    await _settle(tester);
    await choose(
      tester,
      find.byType(KezinSelectField<AgeCheckResolution>),
      outcome,
    );
    await choose(
      tester,
      find.byType(KezinSelectField<String>).last,
      'P15 · Spam',
    );
    await tester.enterText(
      find.descendant(
        of: find.descendant(
          of: find.byType(KezinDialog<bool>),
          matching: find.byType(KezinTextArea),
        ),
        matching: find.byType(EditableText),
      ),
      'Proof was not accepted',
    );
    await _settle(tester);
    await tester.tap(dialogButton('Record outcome'));
    await _settle(tester);
  }

  group('age check in the timeline', () {
    testWidgets(
      'a suspected-minor suspension shows the 7-day check, the unpublished '
      'events and the phone flag',
      (tester) async {
        await pump(tester, openedCase(_case([_suspension()])));

        expect(find.textContaining('Age check until'), findsOneWidget);
        expect(
          find.textContaining(
            'events are unpublished while the check runs',
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining('flags the phone number for 30 days'),
          findsOneWidget,
        );
        expect(find.text('Record age check'), findsOneWidget);
      },
    );

    testWidgets('a suspension that is not a suspected minor has no check', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(_case([_suspension(suspectedMinor: false)])),
      );
      expect(find.textContaining('Age check'), findsNothing);
      expect(find.text('Record age check'), findsNothing);
    });

    testWidgets('Refuted restores the account and ends the check', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(
          _case([_suspension(outcome: AgeCheckOutcome.refuted)]),
        ),
      );
      expect(find.textContaining('Age check: refuted'), findsOneWidget);
      expect(find.textContaining('Age check until'), findsNothing);
      expect(find.text('Record age check'), findsNothing);
    });

    testWidgets('Confirmed minor deletes the account and flags the phone', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(
          _case([_suspension(outcome: AgeCheckOutcome.confirmedMinor)]),
        ),
      );
      expect(
        find.textContaining('Age check: confirmed minor'),
        findsOneWidget,
      );
      expect(find.text('Record age check'), findsNothing);
    });

    testWidgets('no decision in 7 days is shown as expired with the date', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(
          _case([_suspension(outcome: AgeCheckOutcome.expired)]),
        ),
      );
      expect(find.textContaining('Age check: no decision by'), findsOneWidget);
      expect(find.textContaining('Dec 4, 2026'), findsWidgets);
      expect(find.text('Record age check'), findsNothing);
    });

    testWidgets('Support reads the check and gets no button', (tester) async {
      await pump(
        tester,
        openedCase(_case([_suspension()]), canAct: false),
      );
      expect(find.textContaining('Age check until'), findsOneWidget);
      expect(find.text('Record age check'), findsNothing);
    });
  });

  group('recording the age check', () {
    AppliedAction applied(AgeCheckOutcome outcome) => AppliedAction(
      action: _suspension(outcome: outcome),
      detail: _case([_suspension(outcome: outcome)]),
    );

    testWidgets('Refuted is sent with the rule and the reason', (
      tester,
    ) async {
      when(() => resolve(any())).thenAnswer(
        (_) async => Right(applied(AgeCheckOutcome.refuted)),
      );
      await pump(tester, openedCase(_case([_suspension()])));
      await fillAndSubmit(tester, outcome: 'Refuted');

      final sent =
          verify(() => resolve(captureAny())).captured.single
              as AgeCheckRequest;
      expect(sent.resolution, AgeCheckResolution.refuted);
      expect(sent.actionId, 'suspension-1');
      expect(sent.ruleCode, 'P15');
      expect(sent.reason, 'Proof was not accepted');
      // The case is replaced by the reloaded one: the check has ended.
      expect(find.textContaining('Age check: refuted'), findsOneWidget);
      expect(find.text('Record age check'), findsNothing);
    });

    testWidgets('Confirmed minor is sent and ends the check', (tester) async {
      when(() => resolve(any())).thenAnswer(
        (_) async => Right(applied(AgeCheckOutcome.confirmedMinor)),
      );
      await pump(tester, openedCase(_case([_suspension()])));
      await fillAndSubmit(tester, outcome: 'Confirmed minor');

      final sent =
          verify(() => resolve(captureAny())).captured.single
              as AgeCheckRequest;
      expect(sent.resolution, AgeCheckResolution.confirmedMinor);
      expect(
        find.textContaining('Age check: confirmed minor'),
        findsOneWidget,
      );
    });

    testWidgets('a check decided meanwhile closes the dialog and reloads', (
      tester,
    ) async {
      when(() => resolve(any())).thenAnswer(
        (_) async => Left(_failure(409, 'ADMIN_REPORT_AGE_CHECK_NOT_PENDING')),
      );
      await pump(tester, openedCase(_case([_suspension()])));
      await fillAndSubmit(tester, outcome: 'Refuted');

      expect(find.byType(KezinDialog<bool>), findsNothing);
      expect(
        find.textContaining('already decided or has ended'),
        findsOneWidget,
      );
      // One read when the page opened and one after the conflict.
      verify(() => getCase(any())).called(2);
    });

    testWidgets('another failure stays in the dialog', (tester) async {
      when(() => resolve(any())).thenAnswer(
        (_) async => Left(_failure(500, 'INTERNAL')),
      );
      await pump(tester, openedCase(_case([_suspension()])));
      await fillAndSubmit(tester, outcome: 'Refuted');

      expect(find.byType(KezinDialog<bool>), findsOneWidget);
      expect(find.text('The outcome was not recorded'), findsOneWidget);
    });

    testWidgets('a missing rule is refused on its field, with no request', (
      tester,
    ) async {
      await pump(tester, openedCase(_case([_suspension()])));
      await tester.tap(find.text('Record age check'));
      await _settle(tester);
      await choose(
        tester,
        find.byType(KezinSelectField<AgeCheckResolution>),
        'Refuted',
      );
      await tester.tap(dialogButton('Record outcome'));
      await _settle(tester);

      verifyNever(() => resolve(any()));
      expect(find.byType(KezinDialog<bool>), findsOneWidget);
    });
  });
}
