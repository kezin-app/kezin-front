import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/event_review_reason.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/assign_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_event_review_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_reply_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_assignment/case_assignment_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_reply/case_reply_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_triage/case_triage_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/event_review/event_review_bloc.dart';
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
import '../../../../helpers/event_review_fixtures.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockGet extends Mock implements GetCaseUseCase {}

class _MockAssign extends Mock implements AssignCaseUseCase {}

class _MockList extends Mock implements ListCasesUseCase {}

class _MockTriage extends Mock implements TriageCaseUseCase {}

class _MockApply extends Mock implements ApplyActionUseCase {}

class _MockReply extends Mock implements ReplyToCaseUseCase {}

class _MockTemplates extends Mock implements ListReplyTemplatesUseCase {}

class _MockReview extends Mock implements GetEventReviewUseCase {}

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

CaseDetail _reviewCase({
  ReportCaseStatus status = ReportCaseStatus.received,
  bool overdue = false,
  String eventState = 'under_review',
}) => caseDetail(
  kind: ReportCaseKind.eventReview,
  status: status,
  overdue: overdue,
  reporter: null,
  description: null,
  severity: null,
  snapshot: snapshotOf(CaseSnapshotDetails(eventState: eventState)),
);

void main() {
  late _MockGet getCase;
  late _MockApply apply;
  late _MockReview getReview;

  setUpAll(() {
    registerFallbackValue(ReportCaseKind.report);
    registerFallbackValue(const GetCaseParams('x'));
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetEventReviewParams('x'));
    registerFallbackValue(
      const ListCasesParams(query: CaseListQuery.group('x')),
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
    getReview = _MockReview();
    final list = _MockList();
    when(() => list(any())).thenAnswer(
      (_) async => Right(caseListPage(const [])),
    );
    when(
      () => getReview(any()),
    ).thenAnswer((_) async => Right(eventReview(round: 2)));
    await sl.reset();
    sl.registerFactory<CaseListBloc>(
      () => CaseListBloc(list, now: () => fixtureNow),
    );
    sl.registerFactory<EventReviewBloc>(() => EventReviewBloc(getReview));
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
    final triageBloc = CaseTriageBloc(_MockTriage());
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

  Finder pageButton(String label) => find.widgetWithText(KezinButton, label);

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.widgetWithText(KezinButton, label),
  );

  Finder dialogReason() => find.descendant(
    of: find.descendant(
      of: find.byType(KezinDialog<bool>),
      matching: find.byType(KezinTextArea),
    ),
    matching: find.byType(EditableText),
  );

  Finder dialogRule() => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.byType(KezinSelectField<String>),
  );

  Future<void> chooseRule(WidgetTester tester, String option) async {
    await tester.tap(
      find.descendant(of: dialogRule().last, matching: find.byType(Text)).last,
    );
    await _settle(tester);
    await tester.ensureVisible(find.text(option).last);
    await _settle(tester);
    await tester.tap(find.text(option).last);
    await _settle(tester);
  }

  ApplyActionParams sent() =>
      verify(() => apply(captureAny())).captured.single as ApplyActionParams;

  void answerApplied({CaseDetail? detail, CaseActionType? type}) =>
      when(() => apply(any())).thenAnswer(
        (_) async => Right(
          AppliedAction(
            action: caseAction(
              type: type ?? CaseActionType.approveEvent,
            ),
            detail: detail,
          ),
        ),
      );

  group('the review of the event', () {
    testWidgets('shows the reasons, the state and the deadlines', (
      tester,
    ) async {
      when(() => getReview(any())).thenAnswer(
        (_) async => Right(
          eventReview(
            reasons: const [
              EventReviewReason.pilot,
              EventReviewReason.stopWordAmbiguous,
            ],
          ),
        ),
      );

      await pump(tester, openedCase(_reviewCase()));

      verify(() => getReview(const GetEventReviewParams('target-1'))).called(1);
      expect(find.text('Pre-publication review'), findsOneWidget);
      expect(find.text('Under review'), findsWidgets);
      expect(
        find.text(
          'Pilot review of a Public Event, Ambiguous stop-word match',
        ),
        findsOneWidget,
      );
      expect(find.text('Target decision time'), findsOneWidget);
      expect(find.text('Maximum decision time'), findsOneWidget);
      expect(find.text('Always reviewed'), findsNothing);
      expect(pageButton('Approve event'), findsOneWidget);
      expect(pageButton('Decline event'), findsOneWidget);
      expect(pageButton('Keep published'), findsNothing);
      // A review has no severity of its own, but staff can set one, so a ban
      // of the Organizer can follow (BRQ-13 A5).
      expect(pageButton('Set severity'), findsOneWidget);
    });

    testWidgets('a review with no reasons shows a dash', (tester) async {
      when(
        () => getReview(any()),
      ).thenAnswer((_) async => Right(eventReview(reasons: const [])));

      await pump(tester, openedCase(_reviewCase()));

      expect(find.text('Review reasons'), findsOneWidget);
      expect(find.text('-'), findsOneWidget);
    });

    testWidgets('an overdue maximum is marked in words', (tester) async {
      await pump(tester, openedCase(_reviewCase(overdue: true)));

      expect(find.textContaining('Overdue: '), findsWidgets);
    });

    testWidgets('a decided review counts nothing down', (tester) async {
      await pump(
        tester,
        openedCase(
          _reviewCase(status: ReportCaseStatus.decided, overdue: true),
        ),
      );

      expect(find.text('Maximum decision time'), findsOneWidget);
      expect(find.textContaining('Overdue: '), findsNothing);
      expect(find.textContaining('overdue'), findsNothing);
    });

    testWidgets('a two-person event is marked "Always reviewed"', (
      tester,
    ) async {
      when(() => getReview(any())).thenAnswer(
        (_) async => Right(
          eventReview(
            reasons: const [EventReviewReason.twoPerson],
            alwaysReview: true,
          ),
        ),
      );

      await pump(tester, openedCase(_reviewCase(overdue: true)));

      expect(find.text('Always reviewed'), findsOneWidget);
      expect(find.text('Two-person Public Event'), findsOneWidget);
      expect(pageButton('Approve event'), findsOneWidget);
    });

    testWidgets('a gender restriction is a reason', (tester) async {
      when(() => getReview(any())).thenAnswer(
        (_) async => Right(
          eventReview(
            reasons: const [EventReviewReason.genderRestricted],
            alwaysReview: true,
          ),
        ),
      );

      await pump(tester, openedCase(_reviewCase()));

      expect(find.text('Gender restriction'), findsOneWidget);
      expect(find.text('Always reviewed'), findsOneWidget);
    });

    testWidgets('an auto-approved event is flagged and can be kept published', (
      tester,
    ) async {
      when(() => getReview(any())).thenAnswer(
        (_) async => Right(
          eventReview(state: ReviewedEventState.published, flagged: true),
        ),
      );

      await pump(tester, openedCase(_reviewCase(eventState: 'published')));

      expect(find.text('Post-publication review'), findsOneWidget);
      expect(
        find.text('Auto-approved, flagged for post-publication review'),
        findsOneWidget,
      );
      expect(pageButton('Keep published'), findsOneWidget);
      expect(pageButton('Approve event'), findsNothing);
      expect(pageButton('Decline event'), findsNothing);
      // Every action of Story 202.4 stays available.
      expect(pageButton('Apply action'), findsOneWidget);
    });

    testWidgets('Support reads the review and has no control', (tester) async {
      await pump(
        tester,
        openedCase(
          _reviewCase(),
          canAct: false,
          canTriage: false,
          canAssign: false,
        ),
      );

      expect(find.text('Pilot review of a Public Event'), findsOneWidget);
      expect(pageButton('Approve event'), findsNothing);
      expect(pageButton('Decline event'), findsNothing);
    });

    testWidgets('a decided case offers no decision', (tester) async {
      await pump(
        tester,
        openedCase(_reviewCase(status: ReportCaseStatus.decided)),
      );

      expect(pageButton('Approve event'), findsNothing);
      expect(pageButton('Decline event'), findsNothing);
    });

    testWidgets('another kind of case does not load a review', (tester) async {
      await pump(tester, openedCase(caseDetail()));

      verifyNever(() => getReview(any()));
      expect(find.text('Pre-publication review'), findsNothing);
    });

    testWidgets('a failed read can be tried again', (tester) async {
      var calls = 0;
      when(() => getReview(any())).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Left(NoConnectionFailure(source: 'test'))
            : Right(eventReview());
      });

      await pump(tester, openedCase(_reviewCase()));
      expect(
        find.text('The event review could not be loaded'),
        findsOneWidget,
      );
      expect(pageButton('Approve event'), findsNothing);

      await tester.ensureVisible(find.widgetWithText(KezinButton, 'Retry'));
      await tester.tap(find.widgetWithText(KezinButton, 'Retry'));
      await _settle(tester);

      expect(pageButton('Approve event'), findsOneWidget);
    });

    testWidgets('a role that may not read it sees that it is not available', (
      tester,
    ) async {
      when(
        () => getReview(any()),
      ).thenAnswer((_) async => Left(_failure(403, 'FORBIDDEN')));

      await pump(tester, openedCase(_reviewCase()));

      expect(
        find.text('The event review is not available for your role.'),
        findsOneWidget,
      );
    });
  });

  group('a decision', () {
    testWidgets('approve needs no rule and sends the round and the state', (
      tester,
    ) async {
      answerApplied(
        detail: _reviewCase(status: ReportCaseStatus.decided),
      );
      await pump(tester, openedCase(_reviewCase()));

      await tester.tap(pageButton('Approve event'));
      await _settle(tester);
      expect(find.text('Approve the event'), findsWidgets);
      expect(find.text('Rule (optional)'), findsOneWidget);
      await tester.tap(dialogButton('Approve event'));
      await _settle(tester);

      final request = sent().request;
      expect(request.type, CaseActionType.approveEvent);
      expect(request.targetType, ReportTargetType.event);
      expect(request.targetId, 'target-1');
      expect(request.ruleCode, isNull);
      expect(request.reviewRound, 2);
      expect(request.expectedTargetState, 'under_review');
      expect(find.text('Applied: Event approved.'), findsOneWidget);
      expect(pageButton('Approve event'), findsNothing);
      // The review is read again with the case.
      verify(() => getReview(any())).called(greaterThan(1));
    });

    testWidgets('decline needs a rule and a reason', (tester) async {
      answerApplied(
        detail: _reviewCase(status: ReportCaseStatus.decided),
        type: CaseActionType.declineEvent,
      );
      await pump(tester, openedCase(_reviewCase()));

      await tester.tap(pageButton('Decline event'));
      await _settle(tester);
      expect(find.text('Decline the event'), findsWidgets);
      await tester.tap(dialogButton('Decline event'));
      await _settle(tester);

      verifyNever(() => apply(any()));
      expect(find.text('Choose the rule the action cites.'), findsOneWidget);
      expect(find.text('Write the reason.'), findsOneWidget);

      await chooseRule(tester, 'P19 · Sexual-purpose or dating event');
      await tester.enterText(dialogReason(), 'A dating event');
      await tester.tap(dialogButton('Decline event'));
      await _settle(tester);

      final request = sent().request;
      expect(request.type, CaseActionType.declineEvent);
      expect(request.ruleCode, 'P19');
      expect(request.reason, 'A dating event');
      expect(request.reviewRound, 2);
      expect(request.expectedTargetState, 'under_review');
      expect(find.text('Applied: Event declined.'), findsOneWidget);
    });

    testWidgets('an event auto-approved meanwhile offers the post review', (
      tester,
    ) async {
      var reads = 0;
      when(() => getReview(any())).thenAnswer((_) async {
        reads++;
        return Right(
          reads == 1
              ? eventReview()
              : eventReview(
                  state: ReviewedEventState.published,
                  flagged: true,
                ),
        );
      });
      when(
        () => apply(any()),
      ).thenAnswer(
        (_) async => Left(_failure(409, 'ADMIN_REPORT_TARGET_STATE_CONFLICT')),
      );
      await pump(tester, openedCase(_reviewCase()));

      await tester.tap(pageButton('Approve event'));
      await _settle(tester);
      await tester.tap(dialogButton('Approve event'));
      await _settle(tester);

      expect(find.byType(KezinDialog<bool>), findsNothing);
      expect(
        find.textContaining('The event changed meanwhile.'),
        findsOneWidget,
      );
      expect(find.text('Post-publication review'), findsOneWidget);
      expect(
        find.text('Auto-approved, flagged for post-publication review'),
        findsOneWidget,
      );
      expect(pageButton('Keep published'), findsOneWidget);
      expect(pageButton('Approve event'), findsNothing);
      expect(pageButton('Apply action'), findsOneWidget);
    });

    testWidgets('keeping an auto-approved event published sends no rule', (
      tester,
    ) async {
      when(() => getReview(any())).thenAnswer(
        (_) async => Right(
          eventReview(state: ReviewedEventState.published, flagged: true),
        ),
      );
      answerApplied(detail: _reviewCase(status: ReportCaseStatus.decided));
      await pump(tester, openedCase(_reviewCase(eventState: 'published')));

      await tester.tap(pageButton('Keep published'));
      await _settle(tester);
      expect(find.text('Close the post-publication review'), findsOneWidget);
      await tester.tap(dialogButton('Keep published'));
      await _settle(tester);

      final request = sent().request;
      expect(request.type, CaseActionType.approveEvent);
      expect(request.ruleCode, isNull);
      expect(request.expectedTargetState, 'published');
      expect(request.reviewRound, 1);
    });

    testWidgets(
      'an action of Story 202.4 on a flagged event expects it published',
      (
        tester,
      ) async {
        when(() => getReview(any())).thenAnswer(
          (_) async => Right(
            eventReview(state: ReviewedEventState.published, flagged: true),
          ),
        );
        answerApplied(type: CaseActionType.hideContent);
        // The snapshot still says the state of the request.
        await pump(tester, openedCase(_reviewCase()));

        await tester.tap(pageButton('Apply action'));
        await _settle(tester);
        await tester.tap(
          find
              .descendant(
                of: find.byType(KezinSelectField<CaseActionType>),
                matching: find.byType(Text),
              )
              .last,
        );
        await _settle(tester);
        await tester.tap(find.text('Hide content'));
        await _settle(tester);
        await chooseRule(tester, 'R6 · Harassment or stalking');
        await tester.enterText(dialogReason(), 'Harassment');
        await tester.tap(dialogButton('Apply'));
        await _settle(tester);

        final request = sent().request;
        expect(request.type, CaseActionType.hideContent);
        expect(request.expectedTargetState, 'published');
        expect(request.reviewRound, isNull);
      },
    );
  });
}
