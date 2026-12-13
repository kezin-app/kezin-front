import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/decide_appeal_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_appealed_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_appeal_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_automated_decisions_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_decision/appeal_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_templates/appeal_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appealed_action/appealed_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/automated_decisions/automated_decisions_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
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
import 'package:shared/shared.dart' hide AppealSubject;

import '../../../../helpers/age_check_fixtures.dart';
import '../../../../helpers/case_action_fixtures.dart';
import '../../../../helpers/case_fixtures.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockAppealed extends Mock implements GetAppealedActionUseCase {}

class _MockGet extends Mock implements GetCaseUseCase {}

class _MockAssign extends Mock implements AssignCaseUseCase {}

class _MockList extends Mock implements ListCasesUseCase {}

class _MockTriage extends Mock implements TriageCaseUseCase {}

class _MockApply extends Mock implements ApplyActionUseCase {}

class _MockReply extends Mock implements ReplyToCaseUseCase {}

class _MockTemplates extends Mock implements ListReplyTemplatesUseCase {}

class _MockDecide extends Mock implements DecideAppealUseCase {}

class _MockAppealTemplates extends Mock implements ListAppealTemplatesUseCase {}

class _MockAutomated extends Mock implements ListAutomatedDecisionsUseCase {}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

AdminApiFailure _failure(int status, String code, {DateTime? retryAt}) =>
    AdminApiFailure(
      source: 'test',
      statusCode: status,
      errorCode: code,
      retryAt: retryAt,
      details: FailureDetails(statusCode: status),
    );

const _templates = [
  ReplyTemplate(
    id: 'template-up',
    title: 'Appeal upheld',
    body: 'Appeal {case_number}: we reversed the decision.',
    appealOutcome: AppealOutcome.upheld,
  ),
  ReplyTemplate(
    id: 'template-no',
    title: 'Appeal rejected',
    body: 'Appeal {case_number}: the decision stays.',
    appealOutcome: AppealOutcome.rejected,
  ),
];

AutomatedDecision _decision(
  String id,
  AutomatedDecisionType type, {
  bool lifted = false,
}) => AutomatedDecision(
  id: id,
  userId: 'user-reporter',
  type: type,
  metricName: 'metric',
  metricValue: 4,
  threshold: 3,
  unit: AutomatedDecisionUnit.count,
  isLifted: lifted,
  appliedAt: fixtureNow.subtract(const Duration(days: 2)),
  endsAt: lifted ? null : fixtureNow.add(const Duration(days: 5)),
  liftedAt: lifted ? fixtureNow : null,
);

void main() {
  late _MockGet getCase;
  late _MockApply apply;
  late _MockAppealed appealed;
  late _MockDecide decide;
  late _MockAutomated automated;
  late _MockAppealTemplates appealTemplates;

  setUpAll(() {
    registerFallbackValue(ReportCaseKind.report);
    registerFallbackValue(const GetCaseParams('x'));
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetAppealedActionParams('x'));
    registerFallbackValue(const ListAutomatedDecisionsParams('x'));
    registerFallbackValue(
      const ListCasesParams(query: CaseListQuery.group('x')),
    );
    registerFallbackValue(
      DecideAppealParams(
        detail: appealCase(),
        outcome: AppealOutcome.upheld,
        ruleCode: 'R6',
        reason: 'x',
        templateId: 'x',
        text: 'x',
      ),
    );
    registerFallbackValue(
      const ApplyActionParams(
        request: ActionRequest(
          type: CaseActionType.warn,
          targetType: ReportTargetType.user,
          targetId: 'x',
        ),
      ),
    );
  });

  setUp(() async {
    getCase = _MockGet();
    apply = _MockApply();
    decide = _MockDecide();
    automated = _MockAutomated();
    final list = _MockList();
    when(() => list(any())).thenAnswer(
      (_) async => Right(caseListPage(const [])),
    );
    when(() => automated(any())).thenAnswer(
      (_) async => Right([
        _decision('ad-1', AutomatedDecisionType.invitationCooldown),
        _decision('ad-2', AutomatedDecisionType.eventAutoHide, lifted: true),
      ]),
    );
    appealTemplates = _MockAppealTemplates();
    when(() => appealTemplates(any())).thenAnswer(
      (_) async => const Right(_templates),
    );
    appealed = _MockAppealed();
    when(() => appealed(any())).thenAnswer(
      (_) async => Right(
        caseAction(ruleCode: 'R6', reason: 'Harassment in the chat'),
      ),
    );
    await sl.reset();
    sl
      ..registerFactory<AppealedActionBloc>(
        () => AppealedActionBloc(appealed),
      )
      ..registerFactory<CaseListBloc>(
        () => CaseListBloc(list, now: () => fixtureNow),
      )
      ..registerFactory<AppealDecisionBloc>(() => AppealDecisionBloc(decide))
      ..registerFactory<AppealTemplatesBloc>(
        () => AppealTemplatesBloc(appealTemplates),
      )
      ..registerFactory<AutomatedDecisionsBloc>(
        () => AutomatedDecisionsBloc(automated),
      );
  });

  tearDown(sl.reset);

  Future<void> pump(WidgetTester tester, OpenedCase opened) async {
    when(() => getCase(any())).thenAnswer((_) async => Right(opened));
    tester.view.physicalSize = const Size(1500, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = CaseBloc(getCase, now: () => fixtureNow)
      ..add(const CaseStartedEvent('appeal-1'));
    addTearDown(bloc.close);
    final assignment = CaseAssignmentBloc(_MockAssign());
    addTearDown(assignment.close);
    final triageBloc = CaseTriageBloc(_MockTriage());
    addTearDown(triageBloc.close);
    final actionBloc = caseActionBloc(apply);
    addTearDown(actionBloc.close);
    final replyBloc = CaseReplyBloc(_MockReply());
    addTearDown(replyBloc.close);
    final replyTemplates = _MockTemplates();
    when(() => replyTemplates(any())).thenAnswer(
      (_) async => const Right(<ReplyTemplate>[]),
    );
    final templatesBloc = ReplyTemplatesBloc(replyTemplates);
    addTearDown(templatesBloc.close);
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
                idleAgeCheckProvider(),
                BlocProvider.value(value: bloc),
                BlocProvider.value(value: assignment),
                BlocProvider.value(value: triageBloc),
                BlocProvider.value(value: actionBloc),
                BlocProvider.value(value: replyBloc),
                BlocProvider.value(value: templatesBloc),
              ],
              child: const CaseView(),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  Finder pageButton(String label) => find.widgetWithText(KezinButton, label);

  Finder dialog() => find.byType(KezinDialog<bool>);

  Finder dialogButton(String label) => find.descendant(
    of: dialog(),
    matching: find.widgetWithText(KezinButton, label),
  );

  Finder dialogText(int index) => find
      .descendant(
        of: find.descendant(of: dialog(), matching: find.byType(KezinTextArea)),
        matching: find.byType(EditableText),
      )
      .at(index);

  Future<void> choose(
    WidgetTester tester,
    Finder field,
    String option,
  ) async {
    await tester.ensureVisible(field);
    await _settle(tester);
    await tester.tap(
      find.descendant(of: field, matching: find.byType(Text)).last,
    );
    await _settle(tester);
    await tester.ensureVisible(find.text(option).last);
    await _settle(tester);
    await tester.tap(find.text(option).last);
    await _settle(tester);
  }

  Finder selects() => find.descendant(
    of: dialog(),
    matching: find.byType(KezinSelectField<String>),
  );

  Future<void> fillDecision(
    WidgetTester tester, {
    String outcome = 'Upheld',
    String template = 'Appeal upheld',
  }) async {
    await tester.tap(
      find.descendant(of: dialog(), matching: find.text(outcome)),
    );
    await _settle(tester);
    await choose(tester, selects().at(0), 'R6 · Harassment or stalking');
    await tester.enterText(dialogText(0), "The photo is the user's own.");
    await _settle(tester);
    await choose(tester, selects().at(1), template);
  }

  DecideAppealParams sent() =>
      verify(() => decide(captureAny())).captured.single as DecideAppealParams;

  CaseDetail closedAppeal(AppealOutcome outcome) => appealCase(
    status: ReportCaseStatus.closed,
    outcome: outcome,
    reply: CaseReply(
      text: 'Appeal C-appeal-1: we reversed the decision.',
      repliedAt: fixtureNow,
      repliedBy: moderatorRef,
    ),
  );

  group('the appeal', () {
    testWidgets('shows what is appealed, the text and the deadlines', (
      tester,
    ) async {
      await pump(tester, openedCase(appealCase()));

      expect(find.text('Appeal'), findsWidgets);
      expect(find.text('The decision was a mistake.'), findsOneWidget);
      expect(find.text('Moderation decision'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Target decision time'), findsOneWidget);
      expect(find.text('Maximum decision time'), findsOneWidget);
      expect(pageButton('Decide appeal'), findsOneWidget);
      expect(pageButton('Open the original case'), findsOneWidget);
    });

    testWidgets('an overdue maximum is marked in words', (tester) async {
      await pump(tester, openedCase(appealCase(overdue: true)));

      expect(find.text('Overdue'), findsWidgets);
    });

    testWidgets('an objection to an automated decision has no decider', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(
          appealCase(
            subject: const AppealSubject(
              type: AppealSubjectType.automatedDecision,
              automatedDecisionId: 'ad-1',
            ),
          ),
        ),
      );

      expect(find.text('Automated decision'), findsWidgets);
      expect(find.text('No staff member (automated)'), findsOneWidget);
      expect(pageButton('Open the original case'), findsNothing);
    });

    testWidgets('a decided appeal shows its outcome and offers no decision', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(closedAppeal(AppealOutcome.upheld)),
      );

      expect(find.text('Appeal outcome'), findsOneWidget);
      expect(find.text('Upheld'), findsOneWidget);
      expect(pageButton('Decide appeal'), findsNothing);
    });

    testWidgets('Support reads it and has no control', (tester) async {
      await pump(
        tester,
        openedCase(
          appealCase(),
          canAct: false,
          canTriage: false,
          canAssign: false,
        ),
      );

      expect(find.text('Moderation decision'), findsOneWidget);
      expect(pageButton('Decide appeal'), findsNothing);
      expect(pageButton('Lift'), findsNothing);
    });
  });

  group('deciding', () {
    testWidgets('upheld sends the outcome, rule, reason, template and text', (
      tester,
    ) async {
      when(() => decide(any())).thenAnswer(
        (_) async => Right(closedAppeal(AppealOutcome.upheld)),
      );
      await pump(tester, openedCase(appealCase()));

      await tester.ensureVisible(pageButton('Decide appeal'));
      await tester.tap(pageButton('Decide appeal'));
      await _settle(tester);
      expect(find.text('Decide the appeal'), findsWidgets);
      await fillDecision(tester);
      expect(
        find.text('Appeal C-appeal-1: we reversed the decision.'),
        findsOneWidget,
      );
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      final params = sent();
      expect(params.outcome, AppealOutcome.upheld);
      expect(params.ruleCode, 'R6');
      expect(params.reason, "The photo is the user's own.");
      expect(params.templateId, 'template-up');
      expect(params.text, 'Appeal C-appeal-1: we reversed the decision.');
      expect(dialog(), findsNothing);
      expect(find.textContaining('Appeal upheld.'), findsOneWidget);
      expect(pageButton('Decide appeal'), findsNothing);
    });

    testWidgets('rejected is sent as rejected', (tester) async {
      when(() => decide(any())).thenAnswer(
        (_) async => Right(closedAppeal(AppealOutcome.rejected)),
      );
      await pump(tester, openedCase(appealCase()));

      await tester.ensureVisible(pageButton('Decide appeal'));
      await tester.tap(pageButton('Decide appeal'));
      await _settle(tester);
      await fillDecision(
        tester,
        outcome: 'Rejected',
        template: 'Appeal rejected',
      );
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      expect(sent().outcome, AppealOutcome.rejected);
      expect(find.textContaining('Appeal rejected.'), findsOneWidget);
    });

    testWidgets('a missing rule is refused on its field, nothing is sent', (
      tester,
    ) async {
      await pump(tester, openedCase(appealCase()));

      await tester.ensureVisible(pageButton('Decide appeal'));
      await tester.tap(pageButton('Decide appeal'));
      await _settle(tester);
      await tester.tap(
        find.descendant(of: dialog(), matching: find.text('Rejected')),
      );
      await _settle(tester);
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      verifyNever(() => decide(any()));
      expect(dialog(), findsOneWidget);
      expect(find.text('Choose the rule the action cites.'), findsOneWidget);
    });

    testWidgets('the 24-hour pause shows when it can be decided', (
      tester,
    ) async {
      when(() => decide(any())).thenAnswer(
        (_) async => Left(
          _failure(
            409,
            'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE',
            retryAt: fixtureNow.add(const Duration(hours: 23)),
          ),
        ),
      );
      await pump(tester, openedCase(appealCase()));

      await tester.ensureVisible(pageButton('Decide appeal'));
      await tester.tap(pageButton('Decide appeal'));
      await _settle(tester);
      await fillDecision(tester);
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      expect(dialog(), findsOneWidget);
      expect(find.text('The appeal was not decided'), findsOneWidget);
      expect(find.textContaining('It can be decided from'), findsOneWidget);
      // The form keeps what was typed.
      expect(
        find.text('Appeal C-appeal-1: we reversed the decision.'),
        findsOneWidget,
      );
    });

    testWidgets('an appeal decided meanwhile closes the dialog and reloads', (
      tester,
    ) async {
      when(() => decide(any())).thenAnswer(
        (_) async => Left(_failure(409, 'ADMIN_REPORT_CASE_CLOSED')),
      );
      await pump(tester, openedCase(appealCase()));

      await tester.ensureVisible(pageButton('Decide appeal'));
      await tester.tap(pageButton('Decide appeal'));
      await _settle(tester);
      await fillDecision(tester);
      await tester.tap(dialogButton('Send decision'));
      await _settle(tester);

      expect(dialog(), findsNothing);
      verify(() => getCase(any())).called(2);
    });

    testWidgets('a template failure is shown with a retry', (tester) async {
      var calls = 0;
      when(() => appealTemplates(any())).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Left(NoConnectionFailure(source: 'test'))
            : const Right(_templates);
      });
      await pump(tester, openedCase(appealCase()));

      await tester.ensureVisible(pageButton('Decide appeal'));
      await tester.tap(pageButton('Decide appeal'));
      await _settle(tester);
      expect(
        find.text('The reply templates could not be loaded.'),
        findsOneWidget,
      );

      await tester.tap(dialogButton('Try again'));
      await _settle(tester);

      expect(
        find.text('The reply templates could not be loaded.'),
        findsNothing,
      );
      expect(selects(), findsNWidgets(2));
    });
  });

  group('automated decisions', () {
    testWidgets('are listed with their state and metric', (tester) async {
      await pump(tester, openedCase(appealCase()));

      verify(
        () => automated(const ListAutomatedDecisionsParams('user-reporter')),
      ).called(greaterThanOrEqualTo(1));
      expect(find.text('Automated decisions'), findsWidgets);
      expect(
        find.text('Invitation cooldown: in effect'),
        findsOneWidget,
      );
      expect(
        find.text('Event hidden automatically: lifted'),
        findsOneWidget,
      );
      expect(find.text('4 against a threshold of 3'), findsWidgets);
      expect(pageButton('Lift'), findsOneWidget);
    });

    testWidgets('lifting sends lift_automated_decision with rule and reason', (
      tester,
    ) async {
      when(() => apply(any())).thenAnswer(
        (_) async => Right(
          AppliedAction(
            action: caseAction(type: CaseActionType.liftAutomatedDecision),
            detail: appealCase(),
          ),
        ),
      );
      await pump(tester, openedCase(appealCase()));

      await tester.ensureVisible(pageButton('Lift'));
      await tester.tap(pageButton('Lift'));
      await _settle(tester);
      expect(find.text('Lift the automated decision'), findsWidgets);
      await choose(tester, selects().first, 'R6 · Harassment or stalking');
      await tester.enterText(dialogText(0), 'The count was wrong.');
      await _settle(tester);
      await tester.tap(dialogButton('Lift decision'));
      await _settle(tester);

      final request =
          (verify(() => apply(captureAny())).captured.single
                  as ApplyActionParams)
              .request;
      expect(request.type, CaseActionType.liftAutomatedDecision);
      expect(request.automatedDecisionId, 'ad-1');
      expect(request.targetType, ReportTargetType.user);
      expect(request.targetId, 'user-reporter');
      expect(request.ruleCode, 'R6');
      expect(request.reason, 'The count was wrong.');
      expect(request.liftReason, ActionLiftReason.moderatorLifted);
      expect(dialog(), findsNothing);
      // The list is read again after the action.
      verify(
        () => automated(const ListAutomatedDecisionsParams('user-reporter')),
      ).called(greaterThanOrEqualTo(2));
    });

    testWidgets('a lift without a rule is refused before any request', (
      tester,
    ) async {
      await pump(tester, openedCase(appealCase()));

      await tester.ensureVisible(pageButton('Lift'));
      await tester.tap(pageButton('Lift'));
      await _settle(tester);
      await tester.tap(dialogButton('Lift decision'));
      await _settle(tester);

      verifyNever(() => apply(any()));
      expect(dialog(), findsOneWidget);
    });

    testWidgets('a lifted decision is not offered again', (tester) async {
      when(() => automated(any())).thenAnswer(
        (_) async => Right([
          _decision('ad-1', AutomatedDecisionType.eventAutoHide, lifted: true),
        ]),
      );
      await pump(tester, openedCase(appealCase()));

      expect(pageButton('Lift'), findsNothing);
    });

    testWidgets('a failed read can be tried again', (tester) async {
      var calls = 0;
      when(() => automated(any())).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Left(NoConnectionFailure(source: 'test'))
            : Right([
                _decision('ad-1', AutomatedDecisionType.invitationCooldown),
              ]);
      });

      await pump(tester, openedCase(appealCase()));
      expect(
        find.text('The automated decisions could not be loaded'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.widgetWithText(KezinButton, 'Retry'));
      await tester.tap(find.widgetWithText(KezinButton, 'Retry'));
      await _settle(tester);

      expect(pageButton('Lift'), findsOneWidget);
    });

    testWidgets('a role that may not read them sees that', (tester) async {
      when(() => automated(any())).thenAnswer(
        (_) async => Left(_failure(403, 'FORBIDDEN')),
      );

      await pump(tester, openedCase(appealCase()));

      expect(
        find.text('Automated decisions are not available for your role.'),
        findsOneWidget,
      );
    });

    testWidgets('Support reads the list and has no lift control', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(appealCase(), canAct: false, canTriage: false),
      );

      expect(find.text('Invitation cooldown: in effect'), findsOneWidget);
      expect(pageButton('Lift'), findsNothing);
    });

    testWidgets('another kind of case reads none', (tester) async {
      await pump(tester, openedCase(caseDetail()));

      verifyNever(() => automated(any()));
      expect(find.text('Automated decisions'), findsNothing);
    });
  });
}
