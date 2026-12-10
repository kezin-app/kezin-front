// The appeal form (`/appeal/:id`, BRQ-11 S2 step 3, S4 step 2, AC9) on the
// real route, bloc, use cases and repositories, with the reports server, the
// evidence upload and the gallery picker faked.
import 'package:client_safety/client_safety.dart';
import 'package:client_safety/src/features/reports/data/api/kezin_reports_api.dart'
    as api;
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/safety_ui_support.dart';

String _path(AppealSubject subject, [String id = 'subject-1']) =>
    ClientSafetyPaths.appealOf(id, subject: subject.name);

void _seed(AppealSubject subject, {String id = 'subject-1'}) {
  switch (subject) {
    case AppealSubject.caseReply:
      server.seedCase(
        id: id,
        status: api.ReportCaseStatus.answered,
        canAppeal: true,
      );
    case AppealSubject.moderationDecision:
      server.seedDecision(id: id);
    case AppealSubject.automatedDecision:
      server.seedAutomatedDecision(id: id);
  }
}

const _context = 'I was not at the meetup that day, here is what happened.';

void main() {
  late ClientSafetyLocalizations l10n;
  setUp(() async => l10n = await l10nOf());

  Finder submit() => buttonLabelled(l10n.appealSubmit);
  bool enabled(WidgetTester tester) =>
      tester.widget<KezinButton>(submit()).onPressed != null;

  group('subject kinds and account states', () {
    for (final subject in AppealSubject.values) {
      for (final viewer in [member, suspended, banned]) {
        testWidgets('${subject.name} as ${viewer.label}', (tester) async {
          await startEnv(tester, viewer);
          _seed(subject);
          await pumpSafety(tester, _path(subject), size: tallPhone);
          // The automated measure gets the 3-working-day intro (S4).
          expect(
            find.text(
              subject == AppealSubject.automatedDecision
                  ? l10n.appealAutomatedIntro
                  : l10n.appealIntro,
            ),
            findsOneWidget,
          );
          expect(
            find.text(
              subject == AppealSubject.automatedDecision
                  ? l10n.appealIntro
                  : l10n.appealAutomatedIntro,
            ),
            findsNothing,
          );
          expect(find.byType(KezinTextArea), findsOneWidget);
          expect(find.byType(KezinCheckbox), findsNothing);
          expect(find.byType(KezinSwitch), findsNothing);
          // The text is optional: submit is enabled with an empty text.
          expect(enabled(tester), isTrue);
          await tester.tap(submit());
          await settleClient(tester);
          expect(find.text(l10n.appealSentTitle), findsOneWidget);
          expect(
            server.appealsFiled.single.subjectType.value,
            switch (subject) {
              AppealSubject.caseReply => 'case_reply',
              AppealSubject.moderationDecision => 'moderation_decision',
              AppealSubject.automatedDecision => 'automated_decision',
            },
          );
          expect(server.appealsFiled.single.subjectId, 'subject-1');
        });
      }
    }

    testWidgets('an unknown subject name falls back to a moderation '
        'decision', (tester) async {
      await startEnv(tester, member);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        ClientSafetyPaths.appealOf('subject-1', subject: 'nonsense'),
        size: tallPhone,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(
        server.appealsFiled.single.subjectType,
        api.ReportAppealSubjectType.moderationDecision,
      );
    });

    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('texts in ${locale.languageCode} avoid the forbidden words', (
        tester,
      ) async {
        await startEnv(tester, member);
        _seed(AppealSubject.automatedDecision);
        await pumpSafety(
          tester,
          _path(AppealSubject.automatedDecision),
          locale: locale,
          size: tallPhone,
        );
        expect(
          allText(tester),
          isNot(matches(forbiddenFor(locale.languageCode))),
        );
      });
    }
  });

  group('the optional text', () {
    testWidgets('empty or 20-1000 characters; one to 19 shows a hint', (
      tester,
    ) async {
      await startEnv(tester, member);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      await enterIn(tester, KezinTextArea, 'too short');
      expect(enabled(tester), isFalse);
      expect(find.text(l10n.reportFormCommentTooShort), findsOneWidget);
      await enterIn(tester, KezinTextArea, _context);
      expect(enabled(tester), isTrue);
      await enterIn(tester, KezinTextArea, '');
      expect(enabled(tester), isTrue);
      await enterIn(tester, KezinTextArea, longText('word ', 1000));
      expect(enabled(tester), isTrue);
    });

    testWidgets('the text travels with the appeal', (tester) async {
      await startEnv(tester, member);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      await enterIn(tester, KezinTextArea, _context);
      await tester.tap(submit());
      await settleClient(tester);
      expect(server.appealsFiled.single.description, _context);
    });
  });

  group('screenshots', () {
    testWidgets('up to three, removable; upload runs with the submit', (
      tester,
    ) async {
      await startEnv(tester, member);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      sl<FakeEvidencePicker>().next = [
        FakeEvidencePicker.photo('a.jpg'),
        FakeEvidencePicker.photo('b.jpg'),
        FakeEvidencePicker.photo('c.jpg'),
        FakeEvidencePicker.photo('d.jpg'),
      ];
      await tester.tap(find.text(l10n.reportFormScreenshots));
      await settleClient(tester);
      expect(find.text('c.jpg'), findsOneWidget);
      expect(find.text('d.jpg'), findsNothing);
      expect(find.text(l10n.reportFormScreenshots), findsNothing);
      await tester.tap(find.text(l10n.reportFormScreenshotRemove(1)));
      await tester.pump();
      expect(find.text('a.jpg'), findsNothing);
      await tester.tap(submit());
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeEvidenceRemoteDataSource.putBytesOp),
        2,
      );
      expect(server.appealsFiled.single.evidenceMediaIds, hasLength(2));
    });
  });

  group('server refusals are localized by error code', () {
    testWidgets('the 14 days passed', (tester) async {
      await startEnv(tester, member);
      server.seedDecision(id: 'subject-1', canAppeal: false);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.appealErrorWindowClosed), findsOneWidget);
      expect(find.text(l10n.appealSentTitle), findsNothing);
      expect(server.appealsFiled, isEmpty);
    });

    testWidgets('already appealed', (tester) async {
      await startEnv(tester, member);
      server.seedDecision(id: 'subject-1', appealCaseId: 'appeal-9');
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.appealErrorAlreadyFiled), findsOneWidget);
      expect(find.text(l10n.appealSentTitle), findsNothing);
    });

    testWidgets('nothing to appeal', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision, 'unknown'),
        size: tallPhone,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.appealErrorNotAllowed), findsOneWidget);
    });

    testWidgets('no network: "not sent", the form and the text stay', (
      tester,
    ) async {
      await startEnv(tester, member);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      await enterIn(tester, KezinTextArea, _context);
      FakeCallControl.instance.failNextOffline(
        FakeReportsRemoteDataSource.createAppealOp,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.appealErrorOffline), findsOneWidget);
      expect(find.byType(KezinTextArea), findsOneWidget);
      expect(enabled(tester), isTrue);
    });

    testWidgets('another failure is the generic error', (tester) async {
      await startEnv(tester, member);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      FakeCallControl.instance.failNext(
        FakeReportsRemoteDataSource.createAppealOp,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.reportFormErrorGeneric), findsOneWidget);
    });

    testWidgets('a guest cannot file an appeal', (tester) async {
      await startEnv(tester, guest);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.appealSentTitle), findsNothing);
      expect(server.appealsFiled, isEmpty);
    });
  });

  group('the acknowledgment and cancel', () {
    testWidgets('an appeal case with its own 20-day deadline', (tester) async {
      await startEnv(tester, member);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.appealSentBody), findsOneWidget);
      expect(find.textContaining('KZ-2026-'), findsOneWidget);
      final appeal = server.cases['appeal-1'];
      expect(appeal, isNotNull);
      if (appeal == null) return;
      expect(appeal.kind, api.ReportCaseKind.appeal);
      expect(
        appeal.dueAt.difference(appeal.createdAt),
        const Duration(days: 20),
      );
      expect(find.byType(KezinTextArea), findsNothing);
    });

    testWidgets('cancel sends nothing and leaves the object unchanged', (
      tester,
    ) async {
      await startEnv(tester, member);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      await enterIn(tester, KezinTextArea, _context);
      await tester.tap(buttonLabelled(l10n.reportFormCancel));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(
          FakeReportsRemoteDataSource.createAppealOp,
        ),
        0,
      );
      expect(server.decisions['subject-1']?.appealCaseId, isNull);
    });
  });

  group('loading shows on the button that started the action', () {
    Future<void> prepare(WidgetTester tester, {bool withFile = false}) async {
      await startEnv(tester, suspended);
      _seed(AppealSubject.moderationDecision);
      await pumpSafety(
        tester,
        _path(AppealSubject.moderationDecision),
        size: tallPhone,
      );
      if (withFile) {
        await tester.tap(find.text(l10n.reportFormScreenshots));
        await settleClient(tester);
      }
    }

    testWidgets('submit appeal: success', (tester) async {
      await prepare(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: submit(),
        operation: FakeReportsRemoteDataSource.createAppealOp,
      );
      expect(find.text(l10n.appealSentTitle), findsOneWidget);
    });

    testWidgets('submit appeal: failure', (tester) async {
      await prepare(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: submit(),
        operation: FakeReportsRemoteDataSource.createAppealOp,
        failWith: (statusCode: 409, errorCode: 'REPORT_APPEAL_WINDOW_CLOSED'),
      );
      expect(find.byType(KezinTextArea), findsOneWidget);
    });

    testWidgets('evidence upload is the loading of submit: success', (
      tester,
    ) async {
      await prepare(tester, withFile: true);
      await expectActionLoadsOnItsButton(
        tester,
        button: submit(),
        operation: FakeEvidenceRemoteDataSource.putBytesOp,
      );
      expect(find.text(l10n.appealSentTitle), findsOneWidget);
    });

    testWidgets('evidence upload is the loading of submit: failure', (
      tester,
    ) async {
      await prepare(tester, withFile: true);
      await expectActionLoadsOnItsButton(
        tester,
        button: submit(),
        operation: FakeEvidenceRemoteDataSource.createUploadOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(KezinTextArea), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('appeal form', (tester, layout) async {
      await startEnv(tester, member);
      _seed(AppealSubject.automatedDecision);
      await layout.pump(
        tester,
        routes: clientSafetyRoutes,
        path: _path(AppealSubject.automatedDecision),
      );
      expect(find.byType(KezinTextArea), findsOneWidget);
    });
  });
}
