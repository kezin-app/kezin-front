import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/decide_appeal_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_appeal_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_automated_decisions_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_decision/appeal_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/appeal_templates/appeal_templates_bloc.dart';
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

class _MockDecide extends Mock implements DecideAppealUseCase {}

class _MockAppealTemplates extends Mock implements ListAppealTemplatesUseCase {}

class _MockAutomated extends Mock implements ListAutomatedDecisionsUseCase {}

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

const _templates = [
  ReplyTemplate(
    id: 'template-action',
    title: 'Action taken',
    body: 'Report {case_number}: we took action.',
    outcome: CaseOutcome.actionTaken,
  ),
  ReplyTemplate(
    id: 'template-none',
    title: 'No violation found',
    body: 'Report {case_number}: no violation found.',
    outcome: CaseOutcome.noViolationFound,
  ),
  ReplyTemplate(id: 'template-short', title: 'Short reply', body: 'Thanks.'),
];

CaseGroupSummary _group() => const CaseGroupSummary(
  groupId: 'group-1',
  kind: CaseGroupKind.target,
  status: CaseGroupStatus.open,
  memberCount: 4,
);

CaseReply _reply() => CaseReply(
  text: 'We reviewed your report.',
  repliedAt: fixtureNow,
  repliedBy: moderatorRef,
  appealUntil: fixtureNow.add(const Duration(days: 14)),
);

void main() {
  late _MockGet getCase;
  late _MockReply reply;
  late _MockTemplates templates;

  setUpAll(() {
    registerFallbackValue(ReportCaseKind.report);
    registerFallbackValue(const GetCaseParams('x'));
    registerFallbackValue(const NoParams());
    registerFallbackValue(const ListAutomatedDecisionsParams('x'));
    registerFallbackValue(
      const ListCasesParams(query: CaseListQuery.group('x')),
    );
    registerFallbackValue(
      ReplyToCaseParams(
        detail: caseDetail(),
        outcome: CaseOutcome.actionTaken,
        templateId: 'x',
        text: 'x',
      ),
    );
  });

  setUp(() async {
    getCase = _MockGet();
    reply = _MockReply();
    templates = _MockTemplates();
    when(() => templates(any()))
        .thenAnswer((_) async => const Right(_templates));
    final list = _MockList();
    when(() => list(any())).thenAnswer(
      (_) async => Right(caseListPage(const <CaseListItem>[])),
    );
    await sl.reset();
    sl.registerFactory<CaseListBloc>(
      () => CaseListBloc(list, now: () => fixtureNow),
    );
  });

  tearDown(sl.reset);

  Future<void> pump(WidgetTester tester, OpenedCase opened) async {
    when(() => getCase(any())).thenAnswer((_) async => Right(opened));
    tester.view.physicalSize = const Size(1500, 4200);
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
    final replyBloc = CaseReplyBloc(reply);
    addTearDown(replyBloc.close);
    final templatesBloc = ReplyTemplatesBloc(templates);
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
                BlocProvider.value(value: triage),
                BlocProvider.value(value: action),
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

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await _settle(tester);
    await tester.tap(finder);
    await _settle(tester);
  }

  /// Opens the template picker and chooses [option].
  Future<void> chooseTemplate(WidgetTester tester, String option) async {
    final field = find.byType(KezinSelectField<String>);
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

  Finder outcome(String label) =>
      find.widgetWithText(KezinRadio<CaseOutcome>, label);

  Finder textField() => find.descendant(
    of: find.widgetWithText(KezinTextArea, 'Reply text'),
    matching: find.byType(EditableText),
  );

  Finder send() => find.widgetWithText(KezinButton, 'Send reply');

  Finder checkbox(String label) => find.widgetWithText(KezinCheckbox, label);

  ReplyToCaseParams sent() =>
      verify(() => reply(captureAny())).captured.single as ReplyToCaseParams;

  testWidgets('the form offers the server templates and only two outcomes', (
    tester,
  ) async {
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );

    expect(find.text('Reply to the reporter'), findsOneWidget);
    expect(outcome('Action taken'), findsOneWidget);
    expect(outcome('No violation found'), findsOneWidget);
    expect(find.byType(KezinRadio<CaseOutcome>), findsNWidgets(2));
    expect(send().evaluate(), isNotEmpty);
    final button = tester.widget<KezinButton>(send());
    expect(button.onPressed, isNull);
    verify(() => templates(any())).called(1);

    final field = find.byType(KezinSelectField<String>);
    await tester.ensureVisible(field);
    await _settle(tester);
    await tester.tap(
      find.descendant(of: field, matching: find.byType(Text)).last,
    );
    await _settle(tester);
    expect(find.text('Short reply'), findsWidgets);
    expect(find.text('Action taken'), findsWidgets);
  });

  testWidgets(
    'a template fills the text with the case number and sets its outcome',
    (tester) async {
      await pump(
        tester,
        openedCase(caseDetail(status: ReportCaseStatus.decided)),
      );

      await chooseTemplate(tester, 'No violation found');

      expect(
        tester.widget<EditableText>(textField()).controller.text,
        'Report C-case-1: no violation found.',
      );
      final group = tester.widget<KezinRadioGroup<CaseOutcome>>(
        find.byType(KezinRadioGroup<CaseOutcome>),
      );
      expect(group.groupValue, CaseOutcome.noViolationFound);
      expect(tester.widget<KezinButton>(send()).onPressed, isNotNull);
    },
  );

  testWidgets('the text is editable and is sent trimmed by the use case', (
    tester,
  ) async {
    when(() => reply(any())).thenAnswer(
      (_) async => Right(
        caseDetail(status: ReportCaseStatus.answered, reply: _reply()),
      ),
    );
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );
    await chooseTemplate(tester, 'No violation found');

    await tester.enterText(textField(), 'Edited text for the reporter.');
    await _settle(tester);
    await tapVisible(tester, send());

    final params = sent();
    expect(params.text, 'Edited text for the reporter.');
    expect(params.templateId, 'template-none');
    expect(params.outcome, CaseOutcome.noViolationFound);
    expect(params.applyToGroup, isFalse);
    expect(params.isBadFaith, isFalse);
  });

  testWidgets('a sent reply replaces the form with the reply and appeal date', (
    tester,
  ) async {
    when(() => reply(any())).thenAnswer(
      (_) async => Right(
        caseDetail(status: ReportCaseStatus.answered, reply: _reply()),
      ),
    );
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );
    await chooseTemplate(tester, 'No violation found');
    await tapVisible(tester, send());

    expect(
      find.text('Reply sent. The reporter sees the status in the app.'),
      findsOneWidget,
    );
    expect(send(), findsNothing);
    expect(find.text('We reviewed your report.'), findsOneWidget);
    expect(find.textContaining('Can be appealed until'), findsOneWidget);
    expect(
      find.text('The reporter sees this status and reply in the app.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'action taken without an action shows the refusal and keeps the text',
    (
      tester,
    ) async {
      when(() => reply(any())).thenAnswer(
        (_) async => Left(_failure(409, 'ADMIN_REPORT_ACTION_REQUIRED')),
      );
      await pump(
        tester,
        openedCase(caseDetail(status: ReportCaseStatus.decided)),
      );
      await chooseTemplate(tester, 'Action taken');
      await tester.enterText(textField(), 'My own words.');
      await _settle(tester);
      await tapVisible(tester, send());

      expect(
        sent().outcome,
        CaseOutcome.actionTaken,
      );
      expect(find.text('The reply was not sent'), findsOneWidget);
      expect(
        find.textContaining('needs at least one action on this case'),
        findsOneWidget,
      );
      // The text stays, so a retry or a sign-in again loses nothing.
      expect(
        tester.widget<EditableText>(textField()).controller.text,
        'My own words.',
      );
    },
  );

  testWidgets('a reply that is not allowed any more reloads the case', (
    tester,
  ) async {
    when(() => reply(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_REPORT_REPLY_NOT_ALLOWED')),
    );
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );
    await tapVisible(tester, outcome('No violation found'));
    await chooseTemplate(tester, 'Short reply');
    await tapVisible(tester, send());

    verify(() => getCase(any())).called(2);
  });

  testWidgets('a closed case shows the closed message', (tester) async {
    when(() => reply(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_REPORT_CASE_CLOSED')),
    );
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );
    await tapVisible(tester, outcome('No violation found'));
    await chooseTemplate(tester, 'Short reply');
    await tapVisible(tester, send());

    expect(find.text('The case is closed.'), findsWidgets);
  });

  testWidgets('a placeholder left in the text is refused before any request', (
    tester,
  ) async {
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );
    await tapVisible(tester, outcome('No violation found'));
    await chooseTemplate(tester, 'Short reply');
    await tester.enterText(textField(), 'Dear {name}, thanks.');
    await _settle(tester);
    await tapVisible(tester, send());

    expect(
      find.text('Fill in the parts in curly braces before you send the reply.'),
      findsOneWidget,
    );
    verifyNever(() => reply(any()));
  });

  testWidgets('bad faith is an unticked checkbox, offered with no violation', (
    tester,
  ) async {
    when(() => reply(any())).thenAnswer(
      (_) async => Right(
        caseDetail(status: ReportCaseStatus.answered, reply: _reply()),
      ),
    );
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );
    expect(checkbox('Mark as bad-faith report'), findsNothing);

    await tapVisible(tester, outcome('Action taken'));
    expect(checkbox('Mark as bad-faith report'), findsNothing);

    await tapVisible(tester, outcome('No violation found'));
    final box = checkbox('Mark as bad-faith report');
    expect(box, findsOneWidget);
    expect(
      tester.widget<KezinCheckbox>(box).selection,
      KezinCheckboxSelection.unchecked,
    );

    await tapVisible(tester, box);
    await chooseTemplate(tester, 'No violation found');
    await tapVisible(tester, send());

    expect(sent().isBadFaith, isTrue);
  });

  testWidgets('a case in a group offers the reply to every reporter, ticked', (
    tester,
  ) async {
    when(() => reply(any())).thenAnswer(
      (_) async => Right(
        caseDetail(
          status: ReportCaseStatus.answered,
          reply: _reply(),
          group: _group(),
        ),
      ),
    );
    await pump(
      tester,
      openedCase(
        caseDetail(status: ReportCaseStatus.decided, group: _group()),
      ),
    );

    final box = checkbox('Send to every reporter of this target');
    expect(box, findsOneWidget);
    expect(
      tester.widget<KezinCheckbox>(box).selection,
      KezinCheckboxSelection.checked,
    );
    expect(find.textContaining('4 reports are in this group'), findsOneWidget);

    await tapVisible(tester, outcome('No violation found'));
    await chooseTemplate(tester, 'Short reply');
    await tapVisible(tester, send());

    expect(sent().applyToGroup, isTrue);
    expect(
      find.text('Reply sent to every reporter of this target.'),
      findsOneWidget,
    );
  });

  // BRQ-13 A3, BRQ-11 R15: no reporter gets another one's case number, so
  // the server, not the form, writes it into a group's reply.
  testWidgets(
    'a group reply keeps the case number placeholder for the server',
    (
      tester,
    ) async {
      when(() => reply(any())).thenAnswer(
        (_) async => Right(
          caseDetail(status: ReportCaseStatus.answered, reply: _reply()),
        ),
      );
      await pump(
        tester,
        openedCase(
          caseDetail(status: ReportCaseStatus.decided, group: _group()),
        ),
      );
      await tapVisible(tester, outcome('No violation found'));
      await chooseTemplate(tester, 'No violation found');
      expect(
        find.text(
          '{case_number} is replaced with each reporter’s own case number.',
        ),
        findsOneWidget,
      );
      await tapVisible(tester, send());

      expect(sent().text, contains('{case_number}'));
    },
  );

  testWidgets('the templates are asked for the kind of the case', (
    tester,
  ) async {
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );

    verify(() => templates(ReportCaseKind.report)).called(1);
    expect(find.textContaining('{case_number}'), findsNothing);
  });

  testWidgets('unticking the group box answers only this case', (tester) async {
    when(() => reply(any())).thenAnswer(
      (_) async => Right(
        caseDetail(status: ReportCaseStatus.answered, reply: _reply()),
      ),
    );
    await pump(
      tester,
      openedCase(
        caseDetail(status: ReportCaseStatus.decided, group: _group()),
      ),
    );
    await tapVisible(tester, checkbox('Send to every reporter of this target'));
    await tapVisible(tester, outcome('No violation found'));
    await chooseTemplate(tester, 'Short reply');
    await tapVisible(tester, send());

    expect(sent().applyToGroup, isFalse);
  });

  testWidgets('a case that is not in a group has no group checkbox', (
    tester,
  ) async {
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );

    expect(checkbox('Send to every reporter of this target'), findsNothing);
  });

  testWidgets('a guest complaint says the reply goes by e-mail', (
    tester,
  ) async {
    when(() => reply(any())).thenAnswer(
      (_) async => Right(
        caseDetail(
          kind: ReportCaseKind.guestComplaint,
          status: ReportCaseStatus.answered,
          reply: _reply(),
          reporterEmail: 'guest@example.test',
        ),
      ),
    );
    await pump(
      tester,
      openedCase(
        caseDetail(
          kind: ReportCaseKind.guestComplaint,
          reporterEmail: 'guest@example.test',
        ),
      ),
    );
    expect(
      find.text(
        'This is a guest complaint. '
        'The reply is sent by e-mail to guest@example.test.',
      ),
      findsOneWidget,
    );

    await tapVisible(tester, outcome('No violation found'));
    await chooseTemplate(tester, 'Short reply');
    await tapVisible(tester, send());

    expect(find.text('Reply sent by e-mail.'), findsOneWidget);
    expect(
      find.text('The reply was sent by e-mail to guest@example.test.'),
      findsOneWidget,
    );
  });

  testWidgets('templates that fail to load can be loaded again', (
    tester,
  ) async {
    var calls = 0;
    when(() => templates(any())).thenAnswer((_) async {
      calls++;
      return calls == 1
          ? Left(_failure(500, 'INTERNAL'))
          : const Right(_templates);
    });
    await pump(
      tester,
      openedCase(caseDetail(status: ReportCaseStatus.decided)),
    );
    expect(
      find.text('The reply templates could not be loaded.'),
      findsOneWidget,
    );

    await tapVisible(tester, find.widgetWithText(KezinButton, 'Try again'));

    expect(find.byType(KezinSelectField<String>), findsOneWidget);
  });

  testWidgets('support sees no form, and an answered case no form either', (
    tester,
  ) async {
    await pump(
      tester,
      openedCase(
        caseDetail(status: ReportCaseStatus.decided),
        canAct: false,
        canTriage: false,
        canAssign: false,
      ),
    );

    expect(find.text('No reply has been sent yet.'), findsOneWidget);
    expect(send(), findsNothing);
    verifyNever(() => templates(any()));
  });

  testWidgets('a case that was answered shows the reply, not the form', (
    tester,
  ) async {
    await pump(
      tester,
      openedCase(
        caseDetail(status: ReportCaseStatus.answered, reply: _reply()),
      ),
    );

    expect(send(), findsNothing);
    expect(find.text('We reviewed your report.'), findsOneWidget);
    expect(find.textContaining('Can be appealed until'), findsOneWidget);
  });

  testWidgets('an appeal gets no reply form here', (tester) async {
    // An appeal is decided in its own section, which reads its blocs.
    final appealTemplates = _MockAppealTemplates();
    when(() => appealTemplates(any())).thenAnswer(
      (_) async => const Right(<ReplyTemplate>[]),
    );
    final automated = _MockAutomated();
    when(() => automated(any())).thenAnswer((_) async => const Right([]));
    sl
      ..registerFactory<AppealDecisionBloc>(
        () => AppealDecisionBloc(_MockDecide()),
      )
      ..registerFactory<AppealTemplatesBloc>(
        () => AppealTemplatesBloc(appealTemplates),
      )
      ..registerFactory<AutomatedDecisionsBloc>(
        () => AutomatedDecisionsBloc(automated),
      );
    await pump(
      tester,
      openedCase(
        caseDetail(
          kind: ReportCaseKind.appeal,
          status: ReportCaseStatus.appealed,
        ),
      ),
    );

    expect(send(), findsNothing);
  });
}
