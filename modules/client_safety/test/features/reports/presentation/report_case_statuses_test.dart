// The report case screen (`/report-case/:caseId`, BRQ-11 S2, R3, A8, AC5):
// every case status with its texts, the fixed deadline, the reasoned reply
// and the appeal entry (only while the 14-day window is open), on the real
// route, bloc, use case and repository.
import 'package:client_safety/client_safety.dart';
import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart'
    as api;
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

import '../../../support/safety_ui_support.dart';

/// What the server holds about the case.
enum _Case {
  received,
  inReview,
  answeredActionTaken,
  answeredNoViolation,
  answeredWindowPassed,
  appealed,
  closed,
  appealUpheld,
  appealRejected,
  appealResolved,
}

const _answered = {
  _Case.answeredActionTaken,
  _Case.answeredNoViolation,
  _Case.answeredWindowPassed,
  _Case.appealed,
  _Case.closed,
  _Case.appealUpheld,
  _Case.appealRejected,
  _Case.appealResolved,
};

final _created = DateTime.utc(2030, 3, 1, 10);
final _due = DateTime.utc(2030, 3, 21, 10);

void _seed(_Case value) {
  final (status, outcome, appealOutcome, canAppeal, kind) = switch (value) {
    _Case.received => (api.ReportCaseStatus.received, null, null, false, null),
    _Case.inReview => (api.ReportCaseStatus.inReview, null, null, false, null),
    _Case.answeredActionTaken => (
      api.ReportCaseStatus.answered,
      api.ReportCaseOutcome.actionTaken,
      null,
      true,
      null,
    ),
    _Case.answeredNoViolation => (
      api.ReportCaseStatus.answered,
      api.ReportCaseOutcome.noViolationFound,
      null,
      true,
      null,
    ),
    _Case.answeredWindowPassed => (
      api.ReportCaseStatus.answered,
      api.ReportCaseOutcome.actionTaken,
      null,
      false,
      null,
    ),
    _Case.appealed => (
      api.ReportCaseStatus.appealed,
      api.ReportCaseOutcome.actionTaken,
      null,
      false,
      null,
    ),
    _Case.closed => (
      api.ReportCaseStatus.closed,
      api.ReportCaseOutcome.noViolationFound,
      null,
      false,
      null,
    ),
    _Case.appealUpheld => (
      api.ReportCaseStatus.closed,
      null,
      api.ReportAppealOutcome.upheld,
      false,
      api.ReportCaseKind.appeal,
    ),
    _Case.appealRejected => (
      api.ReportCaseStatus.closed,
      null,
      api.ReportAppealOutcome.rejected,
      false,
      api.ReportCaseKind.appeal,
    ),
    _Case.appealResolved => (
      api.ReportCaseStatus.closed,
      null,
      api.ReportAppealOutcome.resolved,
      false,
      api.ReportCaseKind.appeal,
    ),
  };
  server.seedCase(
    status: status,
    kind: kind ?? api.ReportCaseKind.report,
    createdAt: _created,
    dueAt: _due,
    canAppeal: canAppeal,
    appealUntil: canAppeal ? _created.add(const Duration(days: 15)) : null,
    outcome: outcome,
    appealOutcome: appealOutcome,
    replyText: 'We looked into it and here is the reasoned reply.',
  );
}

late ClientSafetyLocalizations _l10n;
String _locale = 'en';

String _when(DateTime date, String locale) =>
    DateFormat.yMMMd(locale).add_jm().format(date.toLocal());

final _matrix = <ShownWhen<_Case>>[
  ShownWhen(
    'the case number',
    brq: 'BRQ-11 S2 step 2, R2',
    when: _Case.values.toSet(),
    finder: () => find.text(_l10n.caseNumber('KZ-2026-000123')),
  ),
  ShownWhen(
    'the target and the category',
    brq: 'BRQ-11 S2 step 1',
    when: _Case.values.toSet(),
    finder: () => find.text('Kok-Zhailau hike together'),
  ),
  ShownWhen(
    'the fixed deadline (20 calendar days: 1 March -> 21 March)',
    brq: 'BRQ-11 R3, AC5',
    when: _Case.values.toSet(),
    finder: () => find.text(_l10n.caseDeadline(_when(_due, _locale))),
  ),
  ShownWhen(
    'the timeline title',
    brq: 'BRQ-11 S2 step 2',
    when: _Case.values.toSet(),
    finder: () => find.text(_l10n.caseTimeline),
  ),
  ShownWhen(
    'the reasoned reply with its text',
    brq: 'BRQ-11 S2 step 2, R3',
    when: _answered,
    finder: () =>
        find.text('We looked into it and here is the reasoned reply.'),
  ),
  ShownWhen(
    'the reply heading',
    brq: 'BRQ-11 S2 step 2',
    when: _answered,
    finder: () => find.text(_l10n.caseReply),
  ),
  ShownWhen(
    'the outcome "Action taken" (A8)',
    brq: 'BRQ-11 A8',
    when: {
      _Case.answeredActionTaken,
      _Case.answeredWindowPassed,
      _Case.appealed,
    },
    finder: () => find.text(_l10n.caseOutcomeActionTaken),
  ),
  ShownWhen(
    'the outcome "No violation found" (A8)',
    brq: 'BRQ-11 A8',
    when: {_Case.answeredNoViolation, _Case.closed},
    finder: () => find.text(_l10n.caseOutcomeNoViolation),
  ),
  ShownWhen(
    'the appeal outcome Upheld',
    brq: 'BRQ-11 S4 step 4',
    when: {_Case.appealUpheld},
    finder: () => find.text(_l10n.appealOutcomeUpheld),
  ),
  ShownWhen(
    'the appeal outcome Rejected',
    brq: 'BRQ-11 S4 step 4',
    when: {_Case.appealRejected},
    finder: () => find.text(_l10n.appealOutcomeRejected),
  ),
  ShownWhen(
    'the appeal outcome Resolved',
    brq: 'BRQ-11 A10',
    when: {_Case.appealResolved},
    finder: () => find.text(_l10n.appealOutcomeResolved),
  ),
  ShownWhen(
    'the Appeal button (14 days after the reply)',
    brq: 'BRQ-11 S2 step 3',
    when: {_Case.answeredActionTaken, _Case.answeredNoViolation},
    finder: () => buttonLabelled(_l10n.caseAppeal),
  ),
];

void main() {
  setUp(() async => _l10n = await l10nOf());

  group('who sees what, per case status', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final value in _Case.values) {
        testWidgets('${value.name} in ${locale.languageCode}', (tester) async {
          await startEnv(tester, member);
          _seed(value);
          _l10n = await l10nOf(locale);
          _locale = locale.languageCode;
          await pumpSafety(
            tester,
            ClientSafetyPaths.reportCaseOf('case-1'),
            locale: locale,
          );
          expectShownWhen(_matrix, value);
          expect(
            allText(tester),
            isNot(matches(forbiddenFor(locale.languageCode))),
          );
        });
      }
    }

    testWidgets('the status line names the status of every case', (
      tester,
    ) async {
      for (final entry in {
        _Case.received: _l10n.caseStatusReceived,
        _Case.inReview: _l10n.caseStatusInReview,
        _Case.answeredActionTaken: _l10n.caseStatusAnswered,
        _Case.appealed: _l10n.caseStatusAppealed,
        _Case.closed: _l10n.caseStatusClosed,
      }.entries) {
        await startEnv(tester, member);
        _seed(entry.key);
        await pumpSafety(tester, ClientSafetyPaths.reportCaseOf('case-1'));
        // The status appears as the current status and as a timeline step.
        expect(find.text(entry.value), findsWidgets, reason: entry.key.name);
        expect(find.text(_l10n.caseStatusOther), findsNothing);
      }
    });

    testWidgets('the timeline follows Received, In review, Answered, Closed', (
      tester,
    ) async {
      await startEnv(tester, member);
      _seed(_Case.closed);
      await pumpSafety(tester, ClientSafetyPaths.reportCaseOf('case-1'));
      final received = tester
          .getTopLeft(find.text(_l10n.caseStatusReceived).last)
          .dy;
      final review = tester
          .getTopLeft(find.text(_l10n.caseStatusInReview).last)
          .dy;
      final answered = tester
          .getTopLeft(find.text(_l10n.caseStatusAnswered).last)
          .dy;
      final closed = tester
          .getTopLeft(find.text(_l10n.caseStatusClosed).last)
          .dy;
      expect(
        received < review && review < answered && answered < closed,
        isTrue,
      );
    });
  });

  group('viewers', () {
    for (final viewer in [member, suspended, banned]) {
      testWidgets('${viewer.label} opens its own case', (tester) async {
        await startEnv(tester, viewer);
        _seed(_Case.answeredActionTaken);
        await pumpSafety(tester, ClientSafetyPaths.reportCaseOf('case-1'));
        expect(find.text(_l10n.caseNumber('KZ-2026-000123')), findsOneWidget);
        expect(buttonLabelled(_l10n.caseAppeal), findsOneWidget);
      });
    }

    testWidgets('a guest never sees a case (the server answers 401)', (
      tester,
    ) async {
      await startEnv(tester, guest);
      _seed(_Case.answeredActionTaken);
      await pumpSafety(tester, ClientSafetyPaths.reportCaseOf('case-1'));
      expect(find.text(_l10n.caseNumber('KZ-2026-000123')), findsNothing);
      expect(find.text(_l10n.caseReply), findsNothing);
      expect(buttonLabelled(_l10n.caseAppeal), findsNothing);
    });

    testWidgets("a case that is not the viewer's shows no content", (
      tester,
    ) async {
      await startEnv(tester, member);
      await pumpSafety(
        tester,
        ClientSafetyPaths.reportCaseOf('somebody-elses'),
      );
      expect(find.text(_l10n.caseTimeline), findsNothing);
    });
  });

  group('the Appeal entry', () {
    testWidgets('opens the appeal form for the reply of the case', (
      tester,
    ) async {
      await startEnv(tester, member);
      _seed(_Case.answeredActionTaken);
      await pumpSafety(tester, ClientSafetyPaths.reportCaseOf('case-1'));
      await tester.tap(buttonLabelled(_l10n.caseAppeal));
      await settleClient(tester);
      expect(find.text(_l10n.appealTitle), findsOneWidget);
      expect(find.text(_l10n.appealIntro), findsOneWidget);
    });

    testWidgets('after the appeal is sent the case reloads and offers no '
        'second Appeal (S-3)', (tester) async {
      await startEnv(tester, member);
      _seed(_Case.answeredActionTaken);
      await pumpSafety(
        tester,
        ClientSafetyPaths.reportCaseOf('case-1'),
        size: tallPhone,
      );
      await tester.tap(buttonLabelled(_l10n.caseAppeal));
      await settleClient(tester);
      await tester.tap(buttonLabelled(_l10n.appealSubmit));
      await settleClient(tester);
      expect(find.text(_l10n.appealSentTitle), findsOneWidget);
      await tester.tap(buttonLabelled(_l10n.reportSentDone));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeReportsRemoteDataSource.getCaseOp),
        2,
        reason: 'the case reloads once an appeal was filed',
      );
      expect(buttonLabelled(_l10n.caseAppeal), findsNothing);
    });
  });

  group('screen states', () {
    testWidgets('offline load: the offline state, Retry loads on its button', (
      tester,
    ) async {
      await startEnv(tester, member);
      _seed(_Case.received);
      FakeCallControl.instance.failNextOffline(
        FakeReportsRemoteDataSource.getCaseOp,
      );
      await pumpSafety(tester, ClientSafetyPaths.reportCaseOf('case-1'));
      expect(find.text(_l10n.reportFormOfflineTitle), findsOneWidget);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(_l10n.reportFormRetry),
        operation: FakeReportsRemoteDataSource.getCaseOp,
      );
      expect(find.text(_l10n.caseNumber('KZ-2026-000123')), findsOneWidget);
    });

    testWidgets('a failed retry keeps the error', (tester) async {
      await startEnv(tester, member);
      _seed(_Case.received);
      FakeCallControl.instance.failNext(FakeReportsRemoteDataSource.getCaseOp);
      await pumpSafety(tester, ClientSafetyPaths.reportCaseOf('case-1'));
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(_l10n.reportFormRetry),
        operation: FakeReportsRemoteDataSource.getCaseOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(_l10n.safetyErrorTitle), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('answered case with a long reply', (
      tester,
      layout,
    ) async {
      await startEnv(tester, member);
      server.seedCase(
        status: api.ReportCaseStatus.answered,
        targetTitle: longText('Very long event title ', 150),
        replyText: longText('A long reasoned reply sentence. ', 900),
        canAppeal: true,
      );
      await layout.pump(
        tester,
        routes: clientSafetyRoutes,
        path: ClientSafetyPaths.reportCaseOf('case-1'),
      );
      expect(find.byType(ListView), findsOneWidget);
    });
  });
}
