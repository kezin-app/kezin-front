import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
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

CaseDetail _eventCase({
  ReportSeverity severity = ReportSeverity.s2,
  ReportCaseStatus status = ReportCaseStatus.triaged,
  List<CaseAction> actions = const [],
  ReportTargetType targetType = ReportTargetType.event,
}) => caseDetail(
  status: status,
  severity: severity,
  actions: actions,
  targetType: targetType,
  snapshot: snapshotOf(const CaseSnapshotDetails(eventState: 'published')),
);

void main() {
  late _MockGet getCase;
  late _MockApply apply;
  late _MockTriage triage;

  setUpAll(() {
    registerFallbackValue(ReportCaseKind.report);
    registerFallbackValue(const GetCaseParams('x'));
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const AssignCaseParams(caseId: 'x', assignee: CaseAssigneeMe()),
    );
    registerFallbackValue(
      const ListCasesParams(query: CaseListQuery.group('x')),
    );
    registerFallbackValue(
      const TriageCaseParams(caseId: 'x', severity: ReportSeverity.s1),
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
    triage = _MockTriage();
    final list = _MockList();
    when(() => list(any())).thenAnswer(
      (_) async => Right(caseListPage(const [])),
    );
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
    final triageBloc = CaseTriageBloc(triage);
    addTearDown(triageBloc.close);
    final actionBloc = caseActionBloc(apply);
    addTearDown(actionBloc.close);
    final replyBloc = CaseReplyBloc(_MockReply());
    addTearDown(replyBloc.close);
    final templates = _MockTemplates();
    when(() => templates(any())).thenAnswer((_) async => const Right([]));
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

  /// Opens the picker of [field] and chooses [option].
  Future<void> choose(
    WidgetTester tester,
    Finder field,
    String option,
  ) async {
    await tester.tap(
      find.descendant(of: field, matching: find.byType(Text)).last,
    );
    await _settle(tester);
    await tester.ensureVisible(find.text(option).last);
    await _settle(tester);
    await tester.tap(find.text(option).last);
    await _settle(tester);
  }

  Finder input(String label) => find
      .descendant(
        of: find.widgetWithText(KezinTextField, label),
        matching: find.byType(EditableText),
      )
      .first;

  Finder typeField() => find.byType(KezinSelectField<CaseActionType>);

  // The rule is the last string select; the restriction kind comes first.
  Finder ruleField() => find.byType(KezinSelectField<String>).last;

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.widgetWithText(KezinButton, label),
  );

  // The triage note of the page is a text area as well: stay in the dialog.
  Finder reasonField() => find.descendant(
    of: find.descendant(
      of: find.byType(KezinDialog<bool>),
      matching: find.byType(KezinTextArea),
    ),
    matching: find.byType(EditableText),
  );

  Future<void> openDialog(WidgetTester tester) async {
    await tester.tap(find.text('Apply action'));
    await _settle(tester);
  }

  ApplyActionParams sent() =>
      verify(() => apply(captureAny())).captured.single as ApplyActionParams;

  void answerApplied({CaseDetail? detail, Failure? followUpFailure}) =>
      when(() => apply(any())).thenAnswer(
        (_) async => Right(
          AppliedAction(
            action: caseAction(),
            detail: detail,
            followUpFailure: followUpFailure,
          ),
        ),
      );

  group('Apply action', () {
    testWidgets('offers the types valid for an event and applies one', (
      tester,
    ) async {
      answerApplied(
        detail: _eventCase(
          actions: [
            caseAction(
              ruleCode: 'R6',
              reason: 'Harassment',
              evidenceRef: 'doc-7',
            ),
          ],
        ),
      );
      await pump(tester, openedCase(_eventCase()));
      expect(find.text('No actions on this case yet.'), findsOneWidget);

      await openDialog(tester);
      expect(find.text('Apply action'), findsWidgets);
      await tester.tap(
        find.descendant(of: typeField(), matching: find.byType(Text)).last,
      );
      await _settle(tester);
      for (final label in [
        'Hide content',
        'Remove content',
        'Unpublish the event',
        'Cancel the event',
        'Warn the user',
        'Restrict the user',
        'Suspend the account',
        'Ban permanently',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Hide profile photo'), findsNothing);
      expect(find.text('Restore'), findsNothing);
      await tester.tap(find.text('Hide content'));
      await _settle(tester);

      await choose(tester, ruleField(), 'R6 · Harassment or stalking');
      await tester.enterText(reasonField(), 'Harassment');
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      final params = sent();
      expect(params.request.caseId, 'case-1');
      expect(params.request.type, CaseActionType.hideContent);
      expect(params.request.targetType, ReportTargetType.event);
      expect(params.request.targetId, 'target-1');
      expect(params.request.ruleCode, 'R6');
      expect(params.request.reason, 'Harassment');
      expect(params.request.isInterim, isFalse);
      expect(params.request.expectedTargetState, 'published');
      expect(params.followUp, isNull);
      // The dialog closed, the case shows the action, with no edit control.
      expect(find.text('Applied: Content hidden.'), findsOneWidget);
      expect(find.text('Content hidden (active)'), findsOneWidget);
      expect(find.text('R6: Harassment'), findsOneWidget);
      expect(find.text('Evidence: doc-7'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('a restrictive action without a rule or reason is not sent', (
      tester,
    ) async {
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Warn the user');

      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      verifyNever(() => apply(any()));
      expect(find.text('Choose the rule the action cites.'), findsOneWidget);
      expect(find.text('Write the reason.'), findsOneWidget);
    });

    testWidgets('restrict asks for the kind and 7 to 30 days', (tester) async {
      answerApplied();
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Restrict the user');
      await choose(tester, ruleField(), 'P15 · Spam');
      await tester.enterText(reasonField(), 'Mass invitations');

      expect(find.text('7 to 30 days.'), findsOneWidget);
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);
      expect(find.text('Choose the restriction.'), findsOneWidget);
      expect(find.text('Enter 7 to 30 days.'), findsOneWidget);
      verifyNever(() => apply(any()));

      await choose(
        tester,
        find
            .descendant(
              of: find.byType(KezinDialog<bool>),
              matching: find.byType(KezinSelectField<String>),
            )
            .first,
        'Approval-only joining',
      );
      await tester.enterText(
        input('Duration, days'),
        '31',
      );
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);
      expect(find.text('Enter 7 to 30 days.'), findsOneWidget);
      verifyNever(() => apply(any()));

      await tester.enterText(
        input('Duration, days'),
        '14',
      );
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      final request = sent().request;
      expect(request.type, CaseActionType.restrict);
      expect(request.restrictionKind, CaseRestrictionKind.approvalOnlyJoining);
      expect(request.durationDays, 14);
      expect(request.targetType, ReportTargetType.user);
      expect(request.targetId, ownerPerson.userId);
    });

    testWidgets('a suspension says what it does and takes 7 to 90 days', (
      tester,
    ) async {
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Suspend the account');

      expect(find.textContaining('chats are frozen'), findsOneWidget);
      expect(find.text('7 to 90 days.'), findsOneWidget);
    });

    testWidgets('only a suspension offers "Suspected minor"', (tester) async {
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      expect(find.text('Suspected minor'), findsNothing);
      await choose(tester, typeField(), 'Warn the user');
      expect(find.text('Suspected minor'), findsNothing);
      await choose(tester, typeField(), 'Suspend the account');
      expect(find.text('Suspected minor'), findsOneWidget);
      expect(find.textContaining('Starts a 7-day age check'), findsOneWidget);
    });

    testWidgets('a suspected-minor suspension is sent with the flag', (
      tester,
    ) async {
      answerApplied();
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Suspend the account');
      expect(
        find.widgetWithText(KezinTextField, 'Duration, days'),
        findsOneWidget,
      );
      await tester.tap(find.text('Suspected minor'));
      await _settle(tester);
      // The age check decides how long it lasts (BRQ-13 A7).
      expect(
        find.widgetWithText(KezinTextField, 'Duration, days'),
        findsNothing,
      );
      await choose(tester, ruleField(), 'P15 · Spam');
      await tester.enterText(reasonField(), 'Looks under 18');
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      final request = sent().request;
      expect(request.type, CaseActionType.suspend);
      expect(request.isSuspectedMinor, isTrue);
      expect(request.durationDays, isNull);
    });

    testWidgets('a suspension without the flag is not a suspected minor', (
      tester,
    ) async {
      answerApplied();
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Suspend the account');
      await choose(tester, ruleField(), 'P15 · Spam');
      await tester.enterText(reasonField(), 'Spam wave');
      await tester.enterText(input('Duration, days'), '7');
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      expect(sent().request.isSuspectedMinor, isFalse);
    });

    testWidgets('a ban says that it waits 24 hours, except on an S1 case', (
      tester,
    ) async {
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Ban permanently');
      expect(find.textContaining('24-hour cooling period'), findsOneWidget);
    });

    testWidgets('a ban on a case not triaged yet says what to do first', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(_eventCase(status: ReportCaseStatus.received)),
      );
      await openDialog(tester);
      await choose(tester, typeField(), 'Ban permanently');

      expect(find.text('Set the severity first'), findsOneWidget);
      expect(find.textContaining('set the severity in the triage'), findsOne);
      expect(find.textContaining('24-hour cooling period'), findsNothing);
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);
      verifyNever(() => apply(any()));
    });

    testWidgets('a ban on an S1 case takes effect at once', (tester) async {
      await pump(
        tester,
        openedCase(_eventCase(severity: ReportSeverity.s1)),
      );
      await openDialog(tester);
      await choose(tester, typeField(), 'Ban permanently');
      expect(find.textContaining('takes effect at once'), findsOneWidget);
      expect(find.textContaining('cooling'), findsNothing);
    });

    testWidgets(
      'a confirmed P19 event can be removed and suspended in one flow',
      (
        tester,
      ) async {
        answerApplied();
        await pump(tester, openedCase(_eventCase()));
        await openDialog(tester);
        await choose(tester, typeField(), 'Remove content');
        expect(find.text('Also suspend the owner (P19)'), findsNothing);
        expect(
          find.text('Authority order reference (optional)'),
          findsOneWidget,
        );

        await choose(
          tester,
          ruleField(),
          'P19 · Sexual-purpose or dating event',
        );
        await tester.enterText(reasonField(), 'A dating event');
        await tester.tap(find.text('Also suspend the owner (P19)'));
        await tester.pump();
        await tester.enterText(
          input('Suspension, days'),
          '45',
        );
        await tester.tap(dialogButton('Apply'));
        await _settle(tester);
        expect(find.text('Enter 7 to 30 days.'), findsOneWidget);
        verifyNever(() => apply(any()));

        await tester.enterText(
          input('Suspension, days'),
          '14',
        );
        await tester.tap(dialogButton('Apply'));
        await _settle(tester);

        final params = sent();
        expect(params.request.type, CaseActionType.removeContent);
        expect(params.request.ruleCode, 'P19');
        expect(params.followUp?.type, CaseActionType.suspend);
        expect(params.followUp?.targetType, ReportTargetType.user);
        expect(params.followUp?.ruleCode, 'P19');
        expect(params.followUp?.durationDays, 14);
      },
    );

    testWidgets('a failing follow-up says so; the first action stays', (
      tester,
    ) async {
      answerApplied(
        detail: _eventCase(),
        followUpFailure: _failure(409, 'ADMIN_REPORT_CASE_CLOSED'),
      );
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Remove content');
      await choose(
        tester,
        ruleField(),
        'P19 · Sexual-purpose or dating event',
      );
      await tester.enterText(reasonField(), 'A dating event');
      await tester.tap(find.text('Also suspend the owner (P19)'));
      await tester.pump();
      await tester.enterText(
        input('Suspension, days'),
        '14',
      );
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      expect(
        find.textContaining('The first action was applied, but the suspension'),
        findsOneWidget,
      );
    });

    testWidgets('a reported avatar is hidden as a profile photo', (
      tester,
    ) async {
      answerApplied();
      await pump(
        tester,
        openedCase(_eventCase(targetType: ReportTargetType.avatar)),
      );
      await openDialog(tester);
      await tester.tap(
        find.descendant(of: typeField(), matching: find.byType(Text)).last,
      );
      await _settle(tester);
      expect(find.text('Hide profile photo'), findsOneWidget);
      expect(find.text('Hide content'), findsNothing);
      await tester.tap(find.text('Hide profile photo'));
      await _settle(tester);
      await choose(tester, ruleField(), 'R13 · My image without consent');
      await tester.enterText(reasonField(), 'Not the person in the photo');
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      final request = sent().request;
      expect(request.type, CaseActionType.hideProfilePhoto);
      expect(request.targetType, ReportTargetType.avatar);
      expect(request.targetId, 'target-1');
    });

    testWidgets('the server missing the rule shows it on the field', (
      tester,
    ) async {
      when(() => apply(any())).thenAnswer(
        (_) async => Left(_failure(422, 'ADMIN_REPORT_RULE_REQUIRED')),
      );
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Hide content');
      await choose(tester, ruleField(), 'R6 · Harassment or stalking');
      await tester.enterText(reasonField(), 'Harassment');
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      // The dialog stays open with the error on the rule field.
      expect(find.text('Choose the rule the action cites.'), findsOneWidget);
      expect(dialogButton('Apply'), findsOneWidget);
    });

    testWidgets('another failure is shown in the dialog', (tester) async {
      when(() => apply(any())).thenAnswer(
        (_) async => Left(_failure(409, 'ADMIN_REPORT_CASE_CLOSED')),
      );
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Hide content');
      await choose(tester, ruleField(), 'R6 · Harassment or stalking');
      await tester.enterText(reasonField(), 'Harassment');
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      expect(find.text('The action was not applied'), findsOneWidget);
      expect(find.text('The case is closed.'), findsOneWidget);
    });

    testWidgets('a changed event closes the dialog and reloads the case', (
      tester,
    ) async {
      when(() => apply(any())).thenAnswer(
        (_) async => Left(_failure(409, 'ADMIN_REPORT_TARGET_STATE_CONFLICT')),
      );
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await choose(tester, typeField(), 'Hide content');
      await choose(tester, ruleField(), 'R6 · Harassment or stalking');
      await tester.enterText(reasonField(), 'Harassment');
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      expect(find.text('Cancel'), findsNothing);
      expect(
        find.textContaining('The event changed meanwhile'),
        findsOneWidget,
      );
      // Opened once, reloaded once.
      verify(() => getCase(any())).called(2);
    });

    testWidgets('cancel closes the dialog without a request', (tester) async {
      await pump(tester, openedCase(_eventCase()));
      await openDialog(tester);
      await tester.tap(find.text('Cancel'));
      await _settle(tester);

      verifyNever(() => apply(any()));
      expect(find.text('Cancel'), findsNothing);
    });

    testWidgets('Support is offered no action control', (tester) async {
      await pump(
        tester,
        openedCase(
          _eventCase(
            actions: [caseAction(ruleCode: 'R6', reason: 'Spam')],
          ),
          canAct: false,
        ),
      );

      expect(find.text('Apply action'), findsNothing);
      expect(find.text('Restore'), findsNothing);
      expect(find.text('Content hidden (active)'), findsOneWidget);
    });

    testWidgets('a closed case is not offered actions', (tester) async {
      await pump(
        tester,
        openedCase(
          _eventCase(
            status: ReportCaseStatus.closed,
            actions: [caseAction()],
          ),
        ),
      );

      expect(find.text('Apply action'), findsNothing);
      expect(find.text('Restore'), findsNothing);
    });

    testWidgets('a platform case without an owner has nothing to apply', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(
          caseDetail(targetType: ReportTargetType.platform, owner: null),
        ),
      );

      expect(find.text('Apply action'), findsNothing);
    });
  });

  group('Restore', () {
    testWidgets('restores an earlier action; rule and reason are optional', (
      tester,
    ) async {
      answerApplied();
      await pump(
        tester,
        openedCase(
          _eventCase(
            actions: [
              caseAction(
                id: 'action-9',
                ruleCode: 'R6',
                reason: 'Harassment',
                targetType: ReportTargetType.avatar,
                targetId: 'media-1',
              ),
              caseAction(
                id: 'action-8',
                type: CaseActionType.suspend,
                status: CaseActionStatus.reverted,
              ),
              caseAction(id: 'action-7', type: CaseActionType.warn),
            ],
          ),
        ),
      );
      // Only the measure still in effect can be restored.
      expect(find.text('Restore'), findsOneWidget);

      await tester.tap(find.text('Restore'));
      await _settle(tester);
      expect(
        find.text('Reverts the earlier action: Content hidden.'),
        findsOneWidget,
      );
      expect(find.text('Rule (optional)'), findsWidgets);
      expect(find.text('Reason (optional)'), findsWidgets);
      expect(find.textContaining('Evidence reference'), findsNothing);

      await tester.tap(dialogButton('Restore'));
      await _settle(tester);

      final request = sent().request;
      expect(request.type, CaseActionType.restore);
      expect(request.revertsActionId, 'action-9');
      expect(request.targetType, ReportTargetType.avatar);
      expect(request.targetId, 'media-1');
      expect(request.ruleCode, isNull);
    });

    testWidgets('a restore that is not allowed shows its message', (
      tester,
    ) async {
      when(() => apply(any())).thenAnswer(
        (_) async =>
            Left(_failure(409, 'ADMIN_REPORT_ACTION_ALREADY_REVERTED')),
      );
      await pump(
        tester,
        openedCase(_eventCase(actions: [caseAction()])),
      );
      await tester.tap(find.text('Restore'));
      await _settle(tester);
      await tester.tap(dialogButton('Restore'));
      await _settle(tester);

      expect(find.text('This action was already restored.'), findsOneWidget);
    });
  });

  group('the timeline of actions', () {
    testWidgets('shows a scheduled ban, dates, restriction and what a restore '
        'reverts', (tester) async {
      await pump(
        tester,
        openedCase(
          _eventCase(
            actions: [
              caseAction(
                id: 'ban-1',
                type: CaseActionType.ban,
                status: CaseActionStatus.scheduled,
                startsAt: fixtureNow.add(const Duration(hours: 24)),
              ),
              caseAction(
                id: 'restrict-1',
                type: CaseActionType.restrict,
                restrictionKind: CaseRestrictionKind.invitationCooldown,
                startsAt: fixtureNow,
                endsAt: fixtureNow.add(const Duration(days: 14)),
                authorityOrderRef: 'ord-3',
              ),
              caseAction(
                id: 'restore-1',
                type: CaseActionType.restore,
                revertsActionId: 'ban-1',
                rejectedAt: fixtureNow,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Ban (scheduled)'), findsOneWidget);
      expect(find.textContaining('Takes effect'), findsOneWidget);
      expect(find.text('Restriction: Invitation cooldown'), findsOneWidget);
      expect(find.textContaining('From '), findsOneWidget);
      expect(find.text('Authority order: ord-3'), findsOneWidget);
      expect(find.text('Reverts the earlier action: Ban.'), findsOneWidget);
      expect(
        find.textContaining('Not applied: the target changed'),
        findsOneWidget,
      );
    });
  });

  group('the interim measure', () {
    testWidgets('"Apply interim measure" offers the interim types only', (
      tester,
    ) async {
      answerApplied();
      await pump(
        tester,
        openedCase(_eventCase(severity: ReportSeverity.s1)),
      );
      expect(find.text('Interim measure pending'), findsOneWidget);

      await tester.tap(find.text('Apply interim measure'));
      await _settle(tester);
      expect(find.text('Apply interim measure'), findsWidgets);
      expect(find.text('Interim measure required'), findsOneWidget);
      // The interim dialog's own button opens the action dialog.
      await tester.tap(
        dialogButton('Apply interim measure'),
      );
      await _settle(tester);

      await tester.tap(
        find.descendant(of: typeField(), matching: find.byType(Text)).last,
      );
      await _settle(tester);
      expect(find.text('Hide content'), findsOneWidget);
      expect(find.text('Suspend the account'), findsOneWidget);
      expect(find.text('Remove content'), findsNothing);
      expect(find.text('Ban permanently'), findsNothing);
      await tester.tap(find.text('Hide content'));
      await _settle(tester);
      await choose(tester, ruleField(), 'R1 · Threat or dangerous behavior');
      await tester.enterText(reasonField(), 'A threat');
      await tester.tap(dialogButton('Apply'));
      await _settle(tester);

      final request = sent().request;
      expect(request.isInterim, isTrue);
      expect(request.type, CaseActionType.hideContent);
      expect(find.text('Interim measure required'), findsNothing);
    });

    testWidgets('cancelling the action dialog returns to the interim dialog', (
      tester,
    ) async {
      await pump(
        tester,
        openedCase(_eventCase(severity: ReportSeverity.s1)),
      );
      await tester.tap(find.text('Apply interim measure'));
      await _settle(tester);
      await tester.tap(
        dialogButton('Apply interim measure'),
      );
      await _settle(tester);
      await tester.tap(find.text('Cancel'));
      await _settle(tester);

      expect(find.text('Interim measure required'), findsOneWidget);
      verifyNever(() => apply(any()));
      await tester.tap(find.text('Apply later'));
      await _settle(tester);
      expect(find.text('Interim measure required'), findsNothing);
      expect(find.text('Interim measure pending'), findsOneWidget);
    });

    testWidgets('Support gets no interim button', (tester) async {
      await pump(
        tester,
        openedCase(
          _eventCase(severity: ReportSeverity.s1),
          canAct: false,
        ),
      );

      expect(find.text('Interim measure pending'), findsOneWidget);
      expect(find.text('Apply interim measure'), findsNothing);
    });
  });
}
