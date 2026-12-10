// The moderation decision (`/decision/:id`, BRQ-11 4.2, R4, AC6) and the
// automated decision (`/automated-decision/:id`, S4, R7, A10, AC8) about
// the viewer, per decision status and account state, on the real routes,
// blocs, use cases and repository.
import 'package:client_safety/client_safety.dart';
import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart'
    as api;
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

import '../../../support/safety_ui_support.dart';

late ClientSafetyLocalizations _l10n;
String _locale = 'en';

String _day(DateTime date) => DateFormat.yMMMd(_locale).format(date.toLocal());

final _decided = DateTime.utc(2030, 6, 10, 12);
final _ends = DateTime.utc(2030, 7, 10, 12);
final _until = DateTime.utc(2030, 6, 24, 12);

// ------------------------------------------------------ moderation decision

enum _Decision { appealable, permanent, windowPassed, alreadyAppealed }

void _seedDecision(_Decision value) => server.seedDecision(
  decidedAt: _decided,
  endsAt: value == _Decision.permanent ? null : _ends,
  canAppeal: value == _Decision.appealable || value == _Decision.permanent,
  appealUntil: value == _Decision.appealable || value == _Decision.permanent
      ? _until
      : null,
  appealCaseId: value == _Decision.alreadyAppealed ? 'appeal-9' : null,
);

final _decisionMatrix = <ShownWhen<_Decision>>[
  ShownWhen(
    'the decided-on date',
    brq: 'BRQ-11 4.2 (the decision with rule and facts)',
    when: _Decision.values.toSet(),
    finder: () => find.text(_l10n.decisionDecidedOn(_day(_decided))),
  ),
  ShownWhen(
    'the rule with its code',
    brq: 'BRQ-11 4.2, AC6',
    when: _Decision.values.toSet(),
    finder: () => find.text('R6 · Harassment or stalking'),
  ),
  ShownWhen(
    'the facts relied on',
    brq: 'BRQ-11 AC6',
    when: _Decision.values.toSet(),
    finder: () =>
        find.text('Three participants described repeated unwanted messages.'),
  ),
  ShownWhen(
    'the end date of a fixed-term decision',
    brq: 'spec 111.3 (duration)',
    when: {
      _Decision.appealable,
      _Decision.windowPassed,
      _Decision.alreadyAppealed,
    },
    finder: () => find.text(_l10n.decisionEndsOn(_day(_ends))),
  ),
  ShownWhen(
    'the Appeal button (14 days)',
    brq: 'BRQ-11 S2 step 3, 4.2',
    when: {_Decision.appealable, _Decision.permanent},
    finder: () => buttonLabelled(_l10n.caseAppeal),
  ),
  ShownWhen(
    'the appeal deadline',
    brq: 'BRQ-11 S2 step 3',
    when: {_Decision.appealable, _Decision.permanent},
    finder: () => find.text(_l10n.decisionAppealUntil(_day(_until))),
  ),
];

// ------------------------------------------------------ automated decision

enum _Auto {
  appliedWithMetric,
  appliedFixedEnd,
  appliedNoMetric,
  lifted,
  appealPending,
  appealUpheld,
  appealRejected,
  appealResolved,
}

const _autoApplied = {
  _Auto.appliedWithMetric,
  _Auto.appliedFixedEnd,
  _Auto.appliedNoMetric,
  _Auto.appealPending,
  _Auto.appealUpheld,
  _Auto.appealRejected,
  _Auto.appealResolved,
};
const _autoAppealed = {
  _Auto.appealPending,
  _Auto.appealUpheld,
  _Auto.appealRejected,
  _Auto.appealResolved,
};

void _seedAuto(_Auto value) {
  server.seedAutomatedDecision(
    appliedAt: _decided,
    withMetric: value != _Auto.appliedNoMetric,
    endsAt: value == _Auto.appliedFixedEnd ? _ends : null,
    status: value == _Auto.lifted
        ? api.ReportAutomatedDecisionStatus.lifted
        : api.ReportAutomatedDecisionStatus.applied,
    liftedAt: _until,
    canAppeal: !{_Auto.lifted, ..._autoAppealed}.contains(value),
    appealCaseId: _autoAppealed.contains(value) ? 'appeal-3' : null,
    appealStatus: switch (value) {
      _Auto.appealPending => api.ReportCaseStatus.inReview,
      _ when _autoAppealed.contains(value) => api.ReportCaseStatus.closed,
      _ => null,
    },
    appealOutcome: switch (value) {
      _Auto.appealUpheld => api.ReportAppealOutcome.upheld,
      _Auto.appealRejected => api.ReportAppealOutcome.rejected,
      _Auto.appealResolved => api.ReportAppealOutcome.resolved,
      _ => null,
    },
  );
}

final _autoMatrix = <ShownWhen<_Auto>>[
  ShownWhen(
    'the applied-on date',
    brq: 'BRQ-11 S4 step 1',
    when: _autoApplied,
    finder: () => find.text(_l10n.automatedDecisionAppliedOn(_day(_decided))),
  ),
  ShownWhen(
    'the lifted-on date',
    brq: 'BRQ-11 4.6 (Applied -> Lifted)',
    when: {_Auto.lifted},
    finder: () => find.text(_l10n.automatedDecisionLiftedOn(_day(_until))),
  ),
  ShownWhen(
    'what changed',
    brq: 'BRQ-11 S4 step 1',
    when: _Auto.values.toSet(),
    finder: () => find.text(_l10n.automatedDecisionWhatChanged),
  ),
  ShownWhen(
    'the metric against its threshold (40 % < 50 %)',
    brq: 'BRQ-11 S4 step 1, AC8',
    when: _Auto.values.toSet().difference({_Auto.appliedNoMetric}),
    finder: () => find.text('40 % < 50 %'),
  ),
  ShownWhen(
    'the "why" heading',
    brq: 'BRQ-11 S4 step 1',
    when: _Auto.values.toSet().difference({_Auto.appliedNoMetric}),
    finder: () => find.text(_l10n.automatedDecisionWhy),
  ),
  ShownWhen(
    'how the measure is lifted',
    brq: 'BRQ-11 S4 step 1 (duration or how to lift it)',
    when: _autoApplied,
    finder: () => find.text(_l10n.automatedDecisionHowToLift),
  ),
  ShownWhen(
    'the fixed end date',
    brq: 'BRQ-11 S4 step 1',
    when: {_Auto.appliedFixedEnd},
    finder: () => find.text(_l10n.decisionEndsOn(_day(_ends))),
  ),
  ShownWhen(
    'the Appeal button',
    brq: 'BRQ-11 S4 step 1 ("Appeal" while it applies)',
    when: {
      _Auto.appliedWithMetric,
      _Auto.appliedFixedEnd,
      _Auto.appliedNoMetric,
    },
    finder: () => buttonLabelled(_l10n.caseAppeal),
  ),
  ShownWhen(
    'the 3-working-day review note',
    brq: 'BRQ-11 R7, AC9',
    when: {
      _Auto.appliedWithMetric,
      _Auto.appliedFixedEnd,
      _Auto.appliedNoMetric,
      _Auto.appealPending,
    },
    finder: () => find.text(_l10n.automatedDecisionReviewNote),
  ),
  ShownWhen(
    'the appeal section',
    brq: 'BRQ-11 S4 step 2',
    when: _autoAppealed,
    finder: () => find.text(_l10n.automatedDecisionAppeal),
  ),
  ShownWhen(
    'the Open appeal button',
    brq: 'BRQ-11 S4 step 2 (appears in My requests as an appeal)',
    when: _autoAppealed,
    finder: () => buttonLabelled(_l10n.automatedDecisionOpenAppeal),
  ),
  ShownWhen(
    'the appeal still in review',
    brq: 'BRQ-11 S4 step 3',
    when: {_Auto.appealPending},
    finder: () => find.text(_l10n.caseStatusInReview),
  ),
  ShownWhen(
    'appeal outcome Upheld',
    brq: 'BRQ-11 S4 step 4',
    when: {_Auto.appealUpheld},
    finder: () => find.text(_l10n.appealOutcomeUpheld),
  ),
  ShownWhen(
    'appeal outcome Rejected',
    brq: 'BRQ-11 S4 step 4',
    when: {_Auto.appealRejected},
    finder: () => find.text(_l10n.appealOutcomeRejected),
  ),
  ShownWhen(
    'appeal outcome Resolved (metric recovered)',
    brq: 'BRQ-11 A10',
    when: {_Auto.appealResolved},
    finder: () => find.text(_l10n.appealOutcomeResolved),
  ),
];

void main() {
  setUp(() async => _l10n = await l10nOf());

  Future<void> useLocale(Locale locale) async {
    _l10n = await l10nOf(locale);
    _locale = locale.languageCode;
  }

  group('moderation decision: who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final value in _Decision.values) {
        testWidgets('${value.name} in ${locale.languageCode}', (tester) async {
          await startEnv(tester, member);
          await useLocale(locale);
          _seedDecision(value);
          await pumpSafety(
            tester,
            ClientSafetyPaths.decisionOf('decision-1'),
            locale: locale,
          );
          expectShownWhen(_decisionMatrix, value);
          expect(find.text('Your account is suspended'), findsOneWidget);
          expect(
            allText(tester),
            isNot(matches(forbiddenFor(locale.languageCode))),
          );
        });
      }
    }

    // BRQ-11 4.2: a reported (suspended or banned) user can still receive
    // the decision and appeal.
    for (final viewer in [member, suspended, banned]) {
      testWidgets('${viewer.label} opens the decision and may appeal', (
        tester,
      ) async {
        await startEnv(tester, viewer);
        _seedDecision(_Decision.appealable);
        await pumpSafety(tester, ClientSafetyPaths.decisionOf('decision-1'));
        expect(find.text('R6 · Harassment or stalking'), findsOneWidget);
        expect(buttonLabelled(_l10n.caseAppeal), findsOneWidget);
      });
    }

    testWidgets('a guest sees no decision (401)', (tester) async {
      await startEnv(tester, guest);
      _seedDecision(_Decision.appealable);
      await pumpSafety(tester, ClientSafetyPaths.decisionOf('decision-1'));
      expect(find.text('R6 · Harassment or stalking'), findsNothing);
      expect(buttonLabelled(_l10n.caseAppeal), findsNothing);
    });

    testWidgets('Appeal opens the appeal form of the decision', (tester) async {
      await startEnv(tester, suspended);
      _seedDecision(_Decision.appealable);
      await pumpSafety(tester, ClientSafetyPaths.decisionOf('decision-1'));
      await tester.tap(buttonLabelled(_l10n.caseAppeal));
      await settleClient(tester);
      expect(find.text(_l10n.appealTitle), findsOneWidget);
      expect(find.text(_l10n.appealIntro), findsOneWidget);
    });

    testWidgets('offline load: Retry loads on its button', (tester) async {
      await startEnv(tester, member);
      _seedDecision(_Decision.appealable);
      FakeCallControl.instance.failNextOffline(
        FakeReportsRemoteDataSource.getDecisionOp,
      );
      await pumpSafety(tester, ClientSafetyPaths.decisionOf('decision-1'));
      expect(find.text(_l10n.reportFormOfflineTitle), findsOneWidget);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(_l10n.reportFormRetry),
        operation: FakeReportsRemoteDataSource.getDecisionOp,
      );
      expect(find.text('R6 · Harassment or stalking'), findsOneWidget);
    });

    testWidgets('a failed retry keeps the error', (tester) async {
      await startEnv(tester, member);
      FakeCallControl.instance.failNext(
        FakeReportsRemoteDataSource.getDecisionOp,
      );
      await pumpSafety(tester, ClientSafetyPaths.decisionOf('decision-1'));
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(_l10n.reportFormRetry),
        operation: FakeReportsRemoteDataSource.getDecisionOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(_l10n.safetyErrorTitle), findsOneWidget);
    });
  });

  group('automated decision: who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final value in _Auto.values) {
        testWidgets('${value.name} in ${locale.languageCode}', (tester) async {
          await startEnv(tester, member);
          await useLocale(locale);
          _seedAuto(value);
          await pumpSafety(
            tester,
            ClientSafetyPaths.automatedDecisionOf('auto-1'),
            locale: locale,
          );
          expectShownWhen(_autoMatrix, value);
          expect(find.text('Approval-only joining'), findsOneWidget);
          expect(
            allText(tester),
            isNot(matches(forbiddenFor(locale.languageCode))),
          );
        });
      }
    }

    for (final viewer in [member, suspended, banned]) {
      testWidgets('${viewer.label} opens the notice and may appeal', (
        tester,
      ) async {
        await startEnv(tester, viewer);
        _seedAuto(_Auto.appliedWithMetric);
        await pumpSafety(
          tester,
          ClientSafetyPaths.automatedDecisionOf('auto-1'),
        );
        expect(find.text('40 % < 50 %'), findsOneWidget);
        expect(buttonLabelled(_l10n.caseAppeal), findsOneWidget);
      });
    }

    testWidgets('a guest sees no notice (401)', (tester) async {
      await startEnv(tester, guest);
      _seedAuto(_Auto.appliedWithMetric);
      await pumpSafety(tester, ClientSafetyPaths.automatedDecisionOf('auto-1'));
      expect(find.text('40 % < 50 %'), findsNothing);
      expect(buttonLabelled(_l10n.caseAppeal), findsNothing);
    });

    testWidgets('appealing from the notice: the form is the automated one and '
        'the notice reloads with the appeal (S4 steps 2-3)', (tester) async {
      await startEnv(tester, member);
      _seedAuto(_Auto.appliedWithMetric);
      await pumpSafety(
        tester,
        ClientSafetyPaths.automatedDecisionOf('auto-1'),
        size: tallPhone,
      );
      await tester.tap(buttonLabelled(_l10n.caseAppeal));
      await settleClient(tester);
      expect(find.text(_l10n.appealAutomatedIntro), findsOneWidget);
      await tester.tap(buttonLabelled(_l10n.appealSubmit));
      await settleClient(tester);
      expect(find.text(_l10n.appealSentTitle), findsOneWidget);
      expect(
        server.appealsFiled.single.subjectType,
        api.ReportAppealSubjectType.automatedDecision,
      );
      await tester.tap(buttonLabelled(_l10n.reportSentDone));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(
          FakeReportsRemoteDataSource.getAutomatedDecisionOp,
        ),
        2,
        reason: 'the notice reloads once an appeal was filed',
      );
      expect(buttonLabelled(_l10n.automatedDecisionOpenAppeal), findsOneWidget);
      expect(buttonLabelled(_l10n.caseAppeal), findsNothing);
    });

    testWidgets('Open appeal opens the appeal case', (tester) async {
      await startEnv(tester, member);
      _seedAuto(_Auto.appealPending);
      server.seedCase(id: 'appeal-3', kind: api.ReportCaseKind.appeal);
      await pumpSafety(
        tester,
        ClientSafetyPaths.automatedDecisionOf('auto-1'),
        size: tallPhone,
      );
      await tester.tap(buttonLabelled(_l10n.automatedDecisionOpenAppeal));
      await settleClient(tester);
      expect(find.text(_l10n.caseTitle), findsOneWidget);
    });

    testWidgets('offline load: Retry loads on its button', (tester) async {
      await startEnv(tester, member);
      _seedAuto(_Auto.appliedWithMetric);
      FakeCallControl.instance.failNextOffline(
        FakeReportsRemoteDataSource.getAutomatedDecisionOp,
      );
      await pumpSafety(tester, ClientSafetyPaths.automatedDecisionOf('auto-1'));
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(_l10n.reportFormRetry),
        operation: FakeReportsRemoteDataSource.getAutomatedDecisionOp,
      );
      expect(find.text('40 % < 50 %'), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('moderation decision with long texts', (
      tester,
      layout,
    ) async {
      await startEnv(tester, suspended);
      server.seedDecision(
        title: longText('Your account is suspended for a long time ', 120),
        ruleTitle: longText('Harassment or stalking of participants ', 100),
        facts: longText('Several participants described the messages. ', 900),
        endsAt: _ends,
        appealUntil: _until,
      );
      await layout.pump(
        tester,
        routes: clientSafetyRoutes,
        path: ClientSafetyPaths.decisionOf('decision-1'),
      );
      expect(find.byType(ListView), findsOneWidget);
    });

    testClientLayouts('automated decision with long texts', (
      tester,
      layout,
    ) async {
      await startEnv(tester, member);
      server.seedAutomatedDecision(
        title: longText('Approval-only joining for the next events ', 120),
        explanation: longText(
          'You can join only events that need approval. ',
          600,
        ),
        howToLift: longText(
          'Reach 50 % reliability over your next events. ',
          500,
        ),
        endsAt: _ends,
      );
      await layout.pump(
        tester,
        routes: clientSafetyRoutes,
        path: ClientSafetyPaths.automatedDecisionOf('auto-1'),
      );
      expect(find.byType(ListView), findsOneWidget);
    });
  });
}
