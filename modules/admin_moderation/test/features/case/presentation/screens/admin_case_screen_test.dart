import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../helpers/accessibility.dart';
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

Finder _radio(String code) =>
    find.widgetWithText(KezinRadio<ReportSeverity>, code);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _MockGet getCase;
  late _MockAssign assign;
  late _MockList listCases;
  late _MockTriage triage;
  late _MockApply apply;
  late List<String> opened;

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
  });

  setUp(() async {
    getCase = _MockGet();
    assign = _MockAssign();
    listCases = _MockList();
    triage = _MockTriage();
    apply = _MockApply();
    opened = [];
    when(() => listCases(any())).thenAnswer(
      (_) async => Right(caseListPage(const [])),
    );
    await sl.reset();
    sl.registerFactory<CaseListBloc>(
      () => CaseListBloc(listCases, now: () => fixtureNow),
    );
  });

  tearDown(sl.reset);

  void answer(Either<Failure, OpenedCase> result) =>
      when(() => getCase(any())).thenAnswer((_) async => result);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = CaseBloc(getCase, now: () => fixtureNow)
      ..add(const CaseStartedEvent('case-1'));
    addTearDown(bloc.close);
    final assignment = CaseAssignmentBloc(assign);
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
        value: AdminPathOpener(opened.add),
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

  group('the case', () {
    testWidgets('shows the case, the report, the target and the timeline', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              evidence: [caseImage('1')],
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Case C-case-1'), findsOneWidget);
      expect(
        find.text('The organizer asked for money at the door.'),
        findsOneWidget,
      );
      expect(find.text('Report'), findsWidgets);
      expect(find.text('Target as it was reported'), findsOneWidget);
      expect(find.text('Timeline'), findsOneWidget);
      expect(find.text('Evidence'), findsOneWidget);
      // The advisory severity of the repetition rule differs from S2.
      expect(find.text('Suggested severity'), findsOneWidget);
      // The fact "S1" and the radio of the triage choice.
      expect(find.text('S1'), findsNWidgets(2));
      verify(() => getCase(const GetCaseParams('case-1'))).called(1);
    });

    testWidgets('an overdue case meets the WCAG 2.2 AA guidelines', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(caseDetail(overdue: true, evidence: [caseImage('1')])),
        ),
      );
      await pump(tester);

      await expectMeetsWcagAa(tester);
    });

    testWidgets('an overdue case is red with the Overdue label in words', (
      tester,
    ) async {
      answer(Right(openedCase(caseDetail(overdue: true))));
      await pump(tester);

      expect(find.text('Overdue'), findsOneWidget);
      for (final mark in ['Overdue', '2 days overdue']) {
        expect(
          tester.widget<Text>(find.text(mark)).style?.color,
          KezinTheme.light().colorScheme.error,
          reason: mark,
        );
      }
    });

    testWidgets('an 80 % case shows the marker and is not red', (tester) async {
      answer(Right(openedCase(caseDetail(alerted: true))));
      await pump(tester);

      expect(find.text('80 % of the time used'), findsOneWidget);
      expect(find.text('Overdue'), findsNothing);
      expect(
        tester.widget<Text>(find.text('80 % of the time used')).style?.color,
        KezinTheme.light().colorScheme.onSurface,
      );
    });

    testWidgets('a one-tap report says it has no text and no evidence', (
      tester,
    ) async {
      answer(Right(openedCase(caseDetail(description: null))));
      await pump(tester);

      expect(find.text('No text: a one-tap report.'), findsOneWidget);
      expect(find.text('No evidence images.'), findsOneWidget);
    });

    testWidgets('a guest complaint shows the e-mail and no reporter', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              kind: ReportCaseKind.guestComplaint,
              reporter: null,
              reporterEmail: 'guest@example.test',
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('guest@example.test'), findsOneWidget);
      expect(find.text('Guest (no account)'), findsOneWidget);
      // No reporter, so no list of their earlier cases.
      expect(find.text('Earlier cases of the reporter'), findsNothing);
    });

    testWidgets('an event target shows its card and change history', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              snapshot: snapshotOf(
                CaseSnapshotDetails(
                  description: 'Open-air meetup',
                  startsAt: DateTime.utc(2026, 12, 1, 18),
                  placeName: 'Central Park',
                  history: const [CaseSnapshotLine(text: 'Time moved')],
                ),
                images: [caseImage('event')],
              ),
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Open-air meetup'), findsOneWidget);
      expect(find.text('Central Park'), findsOneWidget);
      expect(find.text('Change history'), findsOneWidget);
      expect(find.text('Time moved'), findsOneWidget);
      expect(find.text('Photos in the snapshot'), findsOneWidget);
    });

    testWidgets('a profile target shows the about text and its photos', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              targetType: ReportTargetType.user,
              snapshot: snapshotOf(
                const CaseSnapshotDetails(about: 'Likes board games'),
                images: [caseImage('avatar'), caseImage('cover')],
              ),
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Likes board games'), findsOneWidget);
      expect(find.text('Photos in the snapshot'), findsOneWidget);
      expect(find.byType(KezinGallery), findsWidgets);
    });

    testWidgets('a removed photo says the snapshot is all that is left', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              targetType: ReportTargetType.avatar,
              snapshot: snapshotOf(
                CaseSnapshotDetails.empty,
                images: [caseImage('photo')],
                removed: true,
              ),
            ),
          ),
        ),
      );
      await pump(tester);

      expect(
        find.text(
          'The content has been removed. This is the snapshot taken when it '
          'was reported.',
        ),
        findsOneWidget,
      );
      expect(find.text('Photos in the snapshot'), findsOneWidget);
    });

    testWidgets('a message target shows the message and the ones around it', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              targetType: ReportTargetType.message,
              snapshot: snapshotOf(
                const CaseSnapshotDetails(
                  text: 'See you at the entrance.',
                  messages: [
                    CaseSnapshotMessage(
                      senderName: 'Askar',
                      text: 'Where do we meet?',
                      isReported: false,
                    ),
                    CaseSnapshotMessage(
                      senderName: 'Marat',
                      text: 'See you at the entrance.',
                      isReported: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Reported message'), findsOneWidget);
      expect(find.text('Messages around it'), findsOneWidget);
      expect(find.text('Askar: Where do we meet?'), findsOneWidget);
      expect(
        find.text('Marat: See you at the entrance. (reported)'),
        findsOneWidget,
      );
    });

    testWidgets('an invitation target shows its text, sender and event', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              targetType: ReportTargetType.invitation,
              snapshot: snapshotOf(
                const CaseSnapshotDetails(
                  text: 'Join us tonight',
                  senderName: 'Marat',
                  eventTitle: 'Rooftop picnic',
                ),
              ),
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Join us tonight'), findsOneWidget);
      expect(find.text('Marat'), findsOneWidget);
      expect(find.text('Rooftop picnic'), findsOneWidget);
    });

    testWidgets('a target without a snapshot says none was kept', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              targetType: ReportTargetType.platform,
              owner: null,
              noSnapshot: true,
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('No snapshot of the target was kept.'), findsOneWidget);
      expect(
        find.text("Earlier cases about the target's owner"),
        findsNothing,
      );
    });

    testWidgets(
      'earlier actions, the reply and the timeline are lists with no controls',
      (
        tester,
      ) async {
        answer(
          Right(
            openedCase(
              caseDetail(
                status: ReportCaseStatus.answered,
                actions: [
                  CaseAction(
                    id: 'a-1',
                    type: CaseActionType.hideContent,
                    status: CaseActionStatus.active,
                    isInterim: true,
                    ruleCode: 'R6',
                    reason: 'Shows another person',
                    actor: moderatorRef,
                    createdAt: fixtureNow.subtract(const Duration(days: 2)),
                  ),
                ],
                reply: CaseReply(
                  text: 'We removed the photo.',
                  repliedAt: fixtureNow.subtract(const Duration(days: 1)),
                  repliedBy: moderatorRef,
                  appealUntil: fixtureNow.add(const Duration(days: 14)),
                ),
                timeline: [
                  CaseTimelineStep(
                    status: ReportCaseStatus.received,
                    occurredAt: fixtureNow.subtract(const Duration(days: 5)),
                  ),
                  CaseTimelineStep(
                    status: ReportCaseStatus.answered,
                    occurredAt: fixtureNow.subtract(const Duration(days: 1)),
                    actor: moderatorRef,
                  ),
                ],
              ),
              canAssign: false,
            ),
          ),
        );
        await pump(tester);

        expect(find.text('Content hidden, interim (active)'), findsOneWidget);
        expect(find.text('R6: Shows another person'), findsOneWidget);
        expect(find.text('We removed the photo.'), findsOneWidget);
        expect(find.textContaining('Can be appealed until'), findsOneWidget);
        expect(find.text('Answered'), findsWidgets);
        // R6: there is no edit or delete of a log entry.
        expect(find.text('Edit'), findsNothing);
        expect(find.text('Delete'), findsNothing);
      },
    );

    testWidgets('a case with no actions and no reply says so', (tester) async {
      answer(Right(openedCase(caseDetail(), canAct: false)));
      await pump(tester);

      expect(find.text('No actions on this case yet.'), findsOneWidget);
      expect(find.text('No reply has been sent yet.'), findsOneWidget);
    });
  });

  group('links to the target', () {
    testWidgets('open the profile and the event with the case id', (
      tester,
    ) async {
      answer(Right(openedCase(caseDetail())));
      await pump(tester);

      await tester.tap(find.text("Open the owner's profile"));
      await tester.tap(find.text('Open the event card'));

      expect(opened, [
        AdminUsersPaths.profileOf('user-owner', caseId: 'case-1'),
        AdminEventsPaths.eventOf('target-1', caseId: 'case-1'),
      ]);
    });

    testWidgets('a deleted owner has no profile link', (tester) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              owner: const CasePerson(
                userId: 'gone',
                displayName: 'Deleted user',
                isDeleted: true,
              ),
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text("Open the owner's profile"), findsNothing);
    });
  });

  group('earlier cases of both parties', () {
    testWidgets('are listed from the case list and open in the same screen', (
      tester,
    ) async {
      when(() => listCases(any())).thenAnswer(
        (_) async => Right(caseListPage([caseListItem('7')])),
      );
      answer(
        Right(
          openedCase(
            caseDetail(
              reporterHistory: const CasePartyHistory(
                userId: 'user-reporter',
                reportsFiled: 3,
                reportsFiledBadFaith: 1,
                casesAgainst: 0,
                actionsLast12Months: 0,
              ),
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Earlier cases of the reporter'), findsOneWidget);
      expect(
        find.text("Earlier cases about the target's owner"),
        findsOneWidget,
      );
      verify(
        () => listCases(
          const ListCasesParams(
            query: CaseListQuery.reporter('user-reporter'),
            excludeCaseId: 'case-1',
          ),
        ),
      ).called(1);
      verify(
        () => listCases(
          const ListCasesParams(
            query: CaseListQuery.targetOwner('user-owner'),
            excludeCaseId: 'case-1',
          ),
        ),
      ).called(1);
      expect(find.text('Reports filed'), findsOneWidget);
      expect(find.text('Filed in bad faith'), findsOneWidget);

      await tester.tap(find.text('C-7').first);

      expect(opened, [AdminModerationPaths.caseOf('case-7')]);
    });

    testWidgets('say so when there are none', (tester) async {
      answer(Right(openedCase(caseDetail())));
      await pump(tester);

      expect(find.text('No other cases'), findsNWidgets(2));
    });

    testWidgets('a list that fails has its own retry', (tester) async {
      when(() => listCases(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );
      answer(Right(openedCase(caseDetail(owner: null, noSnapshot: true))));
      await pump(tester);

      expect(find.text('No connection'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('assignment', () {
    testWidgets('a moderator assigns to self, to others and unassigns', (
      tester,
    ) async {
      when(() => assign(any())).thenAnswer(
        (_) async => Right(caseDetail(assignee: moderatorRef)),
      );
      answer(
        Right(
          openedCase(
            caseDetail(assignee: moderatorRef),
            staff: const [
              ReportStaffRef(userId: 'staff-9', displayName: 'Admin'),
            ],
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Assign to me'), findsOneWidget);
      await tester.tap(find.text('Change assignee'));
      await _settle(tester);
      expect(find.text('Unassign'), findsOneWidget);
      await tester.tap(find.text('Assign to Admin'));
      await _settle(tester);
      verify(
        () => assign(
          const AssignCaseParams(
            caseId: 'case-1',
            assignee: CaseAssigneeStaff('staff-9'),
          ),
        ),
      ).called(1);

      await tester.tap(find.text('Change assignee'));
      await _settle(tester);
      await tester.tap(find.text('Unassign'));
      await _settle(tester);
      verify(
        () => assign(
          const AssignCaseParams(
            caseId: 'case-1',
            assignee: CaseAssigneeNobody(),
          ),
        ),
      ).called(1);
    });

    testWidgets('the new assignee shows in the case with a snackbar', (
      tester,
    ) async {
      when(() => assign(any())).thenAnswer(
        (_) async => Right(caseDetail(assignee: moderatorRef)),
      );
      answer(Right(openedCase(caseDetail())));
      await pump(tester);
      expect(find.text('Unassigned'), findsOneWidget);
      // Nobody to unassign and nobody else to assign: no menu.
      expect(find.text('Change assignee'), findsNothing);
      // The reload after the assignment brings the server's case.
      answer(Right(openedCase(caseDetail(assignee: moderatorRef))));

      await tester.tap(find.text('Assign to me'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      verify(() => getCase(const GetCaseParams('case-1'))).called(2);
      expect(find.text('Moderator'), findsWidgets);
      expect(find.text('Assigned to Moderator.'), findsOneWidget);
      // Nobody to unassign before; now there is.
      await tester.tap(find.text('Change assignee'));
      await _settle(tester);
      expect(find.text('Unassign'), findsOneWidget);
    });

    testWidgets('a closed case shows why it cannot be reassigned', (
      tester,
    ) async {
      when(() => assign(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 409,
            errorCode: 'ADMIN_REPORT_CASE_CLOSED',
            details: FailureDetails(statusCode: 409),
          ),
        ),
      );
      answer(Right(openedCase(caseDetail())));
      await pump(tester);

      await tester.tap(find.text('Assign to me'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('The case is closed and cannot be reassigned.'),
        findsOneWidget,
      );
    });

    testWidgets('a closed case has its assignment controls disabled', (
      tester,
    ) async {
      answer(
        Right(openedCase(caseDetail(status: ReportCaseStatus.closed))),
      );
      await pump(tester);

      expect(
        tester
            .widget<KezinButton>(
              find.widgetWithText(KezinButton, 'Assign to me'),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('support opens the case read-only: no assignment controls', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(assignee: moderatorRef),
            canAssign: false,
            staff: const [
              ReportStaffRef(userId: 'staff-9', displayName: 'Admin'),
            ],
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Assign to me'), findsNothing);
      expect(find.text('Change assignee'), findsNothing);
      // The assignee is still shown as a fact.
      expect(find.text('Moderator'), findsWidgets);
    });
  });

  group('triage', () {
    testWidgets('shows the suggestion and the repetition count (R5)', (
      tester,
    ) async {
      answer(Right(openedCase(caseDetail())));
      await pump(tester);

      expect(find.text('Triage'), findsOneWidget);
      expect(find.text('Suggested severity: S1'), findsOneWidget);
      expect(
        find.text('1 action of the same level in the last 12 months.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Two actions of the same level within 12 months raise the next case '
          'one level.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('offers S1 to S4 and sends the choice with the note', (
      tester,
    ) async {
      when(() => triage(any())).thenAnswer(
        (_) async => Right(
          caseDetail(
            status: ReportCaseStatus.triaged,
            severity: ReportSeverity.s3,
          ),
        ),
      );
      answer(Right(openedCase(caseDetail())));
      await pump(tester);
      for (final code in ['S1', 'S2', 'S3', 'S4']) {
        expect(_radio(code), findsOneWidget);
      }
      // Nothing is chosen on a received case: the button waits.
      expect(
        tester
            .widget<KezinButton>(
              find.widgetWithText(KezinButton, 'Set severity'),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(_radio('S3'));
      await tester.pump();
      await tester.enterText(
        find.descendant(
          of: find.widgetWithText(KezinTextArea, 'Note (optional)'),
          matching: find.byType(EditableText),
        ),
        '  repeat  ',
      );
      await tester.ensureVisible(find.text('Set severity'));
      await _settle(tester);
      await tester.tap(find.text('Set severity'));
      await _settle(tester);

      verify(
        () => triage(
          const TriageCaseParams(
            caseId: 'case-1',
            severity: ReportSeverity.s3,
            note: '  repeat  ',
          ),
        ),
      ).called(1);
      expect(find.text('Severity set to S3.'), findsOneWidget);
      // The case now shows the server's answer; no dialog for S3.
      expect(find.text('Interim measure required'), findsNothing);
    });

    testWidgets('S1 opens the interim measure dialog, "Apply later" flags it', (
      tester,
    ) async {
      when(() => triage(any())).thenAnswer(
        (_) async => Right(
          caseDetail(
            status: ReportCaseStatus.triaged,
            severity: ReportSeverity.s1,
          ),
        ),
      );
      answer(Right(openedCase(caseDetail())));
      await pump(tester);

      expect(find.text('Interim measure pending'), findsNothing);
      await tester.tap(_radio('S1'));
      await tester.pump();
      await tester.tap(find.text('Set severity'));
      await _settle(tester);

      expect(find.text('Interim measure required'), findsOneWidget);
      expect(find.text('Apply interim measure'), findsWidgets);
      // The scrim does not dismiss it; only "Apply later" does.
      await tester.tapAt(const Offset(5, 5));
      await _settle(tester);
      expect(find.text('Interim measure required'), findsOneWidget);

      await tester.tap(find.text('Apply later'));
      await _settle(tester);

      expect(find.text('Interim measure required'), findsNothing);
      // The case stays flagged.
      expect(find.text('Interim measure pending'), findsOneWidget);
    });

    testWidgets('a triaged S1 case with an interim action is not flagged', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(
              status: ReportCaseStatus.triaged,
              severity: ReportSeverity.s1,
              actions: [
                CaseAction(
                  id: 'a-1',
                  type: CaseActionType.hideContent,
                  status: CaseActionStatus.active,
                  isInterim: true,
                  createdAt: fixtureNow,
                ),
              ],
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Interim measure pending'), findsNothing);
    });

    testWidgets('a triaged case shows its severity chosen and can change it', (
      tester,
    ) async {
      answer(
        Right(
          openedCase(
            caseDetail(status: ReportCaseStatus.triaged),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Triage'), findsOneWidget);
      expect(
        tester
            .widget<KezinButton>(
              find.widgetWithText(KezinButton, 'Set severity'),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('a closed case is not offered triage', (tester) async {
      answer(
        Right(openedCase(caseDetail(status: ReportCaseStatus.closed))),
      );
      await pump(tester);

      expect(find.text('Triage'), findsNothing);
      expect(find.text('Set severity'), findsNothing);
    });

    for (final status in [
      ReportCaseStatus.decided,
      ReportCaseStatus.answered,
      ReportCaseStatus.appealed,
    ]) {
      testWidgets('a ${status.name} case can still be given a severity', (
        tester,
      ) async {
        answer(Right(openedCase(caseDetail(status: status, triaged: false))));
        await pump(tester);

        expect(find.text('Set severity'), findsOneWidget);
        expect(find.text('Not set at triage'), findsOneWidget);
      });
    }

    testWidgets('the category default is only a suggestion', (tester) async {
      answer(Right(openedCase(caseDetail())));
      await pump(tester);

      expect(find.text('Not set at triage'), findsOneWidget);
      expect(find.text('Suggested severity'), findsOneWidget);
    });

    testWidgets('support opens the case without triage', (tester) async {
      answer(
        Right(openedCase(caseDetail(), canAssign: false, canTriage: false)),
      );
      await pump(tester);

      expect(find.text('Triage'), findsNothing);
      expect(find.text('Set severity'), findsNothing);
    });

    testWidgets('a closed case answer shows its message', (tester) async {
      when(() => triage(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 409,
            errorCode: 'ADMIN_REPORT_CASE_CLOSED',
            details: FailureDetails(statusCode: 409),
          ),
        ),
      );
      answer(Right(openedCase(caseDetail())));
      await pump(tester);

      await tester.tap(_radio('S2'));
      await tester.pump();
      await tester.tap(find.text('Set severity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('The case is closed and cannot be triaged.'),
        findsOneWidget,
      );
    });

    testWidgets('a 403 shows that the role cannot triage', (tester) async {
      when(() => triage(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 403,
            errorCode: 'FORBIDDEN',
            details: FailureDetails(statusCode: 403),
          ),
        ),
      );
      answer(Right(openedCase(caseDetail())));
      await pump(tester);

      await tester.tap(_radio('S2'));
      await tester.pump();
      await tester.tap(find.text('Set severity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Your role cannot triage cases.'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('loading shows a progress indicator', (tester) async {
      when(() => getCase(any())).thenAnswer(
        (_) => Future.delayed(
          const Duration(seconds: 5),
          () => Right<Failure, OpenedCase>(openedCase(caseDetail())),
        ),
      );
      await pump(tester);

      expect(find.byType(KezinProgress), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('a 403 is the normal "not available" state', (tester) async {
      answer(
        const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 403,
            errorCode: 'FORBIDDEN',
            details: FailureDetails(statusCode: 403),
          ),
        ),
      );
      await pump(tester);

      expect(find.byType(AdminNotAvailableState), findsOneWidget);
      expect(find.text('Case C-case-1'), findsNothing);
    });

    testWidgets('a missing case says so', (tester) async {
      answer(
        const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 404,
            errorCode: 'REPORT_CASE_NOT_FOUND',
            details: FailureDetails(statusCode: 404),
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Case not found'), findsOneWidget);
    });

    testWidgets('no network has its own state and a retry that reloads', (
      tester,
    ) async {
      answer(const Left(NoConnectionFailure(source: 'test')));
      await pump(tester);
      expect(find.text('No connection'), findsOneWidget);

      answer(Right(openedCase(caseDetail())));
      await tester.tap(find.text('Retry'));
      await _settle(tester);

      expect(find.text('Case C-case-1'), findsOneWidget);
      verify(() => getCase(const GetCaseParams('case-1'))).called(2);
    });

    testWidgets('another failure has an error state and a retry', (
      tester,
    ) async {
      answer(const Left(UnknownFailure(source: 'test')));
      await pump(tester);

      expect(find.text('The case did not load'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  testWidgets('sections and tables are named for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    answer(Right(openedCase(caseDetail())));
    await pump(tester);

    expect(
      find.bySemanticsLabel('Earlier cases of the reporter'),
      findsWidgets,
    );
    expect(find.bySemanticsLabel('Case timeline'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Case C-case-1')).flagsCollection.isHeader,
      isTrue,
    );
    handle.dispose();
  });
}
