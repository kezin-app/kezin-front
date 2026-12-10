// The report form of a signed-in user (`/report`, BRQ-11 S1, S5, A2-A5,
// AC1, AC2, AC4) on the real route, bloc, use cases and repositories, with
// the reports server, the evidence upload and the gallery picker faked.
import 'package:client_safety/client_safety.dart';
import 'package:client_safety/src/features/reports/domain/repositories/pending_reports_store.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/safety_ui_support.dart';

String _path(
  ReportTargetKind kind, {
  String? targetId = 'target-1',
  String? subject = 'Kok-Zhailau hike',
  String? authorId,
  String? authorName,
}) => ClientSafetyPaths.reportOf(
  kind: kind.name,
  targetId: targetId,
  subject: subject,
  authorId: authorId,
  authorName: authorName,
);

const _longEnough = 'He kept sending me threats after the meetup ended.';

Finder _submit(ClientSafetyLocalizations l10n) =>
    buttonLabelled(l10n.reportFormSubmit);

Future<void> _choose(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pump();
}

bool _submitEnabled(WidgetTester tester, ClientSafetyLocalizations l10n) =>
    tester.widget<KezinButton>(_submit(l10n)).onPressed != null;

Future<void> _fillValid(
  WidgetTester tester,
  ClientSafetyLocalizations l10n, {
  String category = 'Spam',
}) async {
  await _choose(tester, category);
  await enterIn(tester, KezinTextArea, _longEnough);
}

void main() {
  late ClientSafetyLocalizations l10n;

  setUp(() async => l10n = await l10nOf());

  group('what the form shows per target kind', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final kind in ReportTargetKind.values) {
        testWidgets('${kind.name} in ${locale.languageCode}', (tester) async {
          await startEnv(tester, member);
          final l = await l10nOf(locale);
          await pumpSafety(
            tester,
            _path(
              kind,
              targetId: kind == ReportTargetKind.platform ? null : 't-1',
            ),
            locale: locale,
            size: tallPhone,
          );
          // BRQ-11 S1 step 2: a category, 20-1000 characters, up to three
          // screenshots, "happened offline", "Kezin may contact me".
          expect(find.byType(KezinReportForm), findsOneWidget);
          expect(find.byType(KezinRadio<String>), findsWidgets);
          expect(find.byType(KezinTextArea), findsOneWidget);
          expect(find.text(l.reportFormScreenshots), findsOneWidget);
          expect(find.text(l.reportFormOffline), findsOneWidget);
          expect(find.text(l.reportFormContact), findsOneWidget);
          // The offline date field only after the box is ticked (A4 of the
          // form: "happened offline (with date)").
          expect(find.byType(KezinDateField), findsNothing);
          // Consents are checkboxes, never switches (project design rule).
          expect(find.byType(KezinCheckbox), findsNWidgets(2));
          expect(find.byType(KezinSwitch), findsNothing);
          // Nothing is chosen yet: submit disabled (A2).
          expect(
            tester.widget<KezinButton>(_submit(l)).onPressed,
            isNull,
          );
          // "Also block" is only for a message with an author (BRQ-09 A8).
          expect(find.text(l.reportFormAlsoBlock), findsNothing);
          // The R4 warning is on screen.
          expect(find.text(l.reportFormNoteDefault), findsOneWidget);
          expect(find.text(l.reportFormEmergencyTitle), findsNothing);
          expect(
            allText(tester),
            isNot(matches(forbiddenFor(locale.languageCode))),
          );
        });
      }
    }

    testWidgets('the subject of an event, a user and Kezin', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      expect(
        find.text(l10n.reportFormSubjectEvent('Kok-Zhailau hike')),
        findsOneWidget,
      );
      await pumpSafety(
        tester,
        _path(ReportTargetKind.platform, targetId: null, subject: null),
        size: tallPhone,
      );
      expect(find.text(l10n.reportFormSubjectPlatform), findsOneWidget);
    });

    testWidgets('a message shows "Also block" with the author', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(
        tester,
        _path(
          ReportTargetKind.message,
          authorId: 'user-9',
          authorName: 'Aigerim',
        ),
        size: tallPhone,
      );
      expect(find.text(l10n.reportFormAlsoBlock), findsOneWidget);
      expect(find.text('Aigerim'), findsOneWidget);
      expect(find.byType(KezinCheckbox), findsNWidgets(3));
    });
  });

  group('categories and their notices', () {
    testWidgets('R1 shows the 112 hint before submission; submit still works', (
      tester,
    ) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.user), size: tallPhone);
      expect(find.text(l10n.reportFormEmergencyTitle), findsNothing);
      await _choose(tester, 'Threat or dangerous behavior');
      expect(find.text(l10n.reportFormEmergencyTitle), findsOneWidget);
      expect(find.text(l10n.reportFormEmergencyAction), findsOneWidget);
      await _choose(tester, 'Spam');
      expect(find.text(l10n.reportFormEmergencyTitle), findsNothing);
      await _choose(tester, 'Threat or dangerous behavior');
      await enterIn(tester, KezinTextArea, _longEnough);
      expect(_submitEnabled(tester, l10n), isTrue);
    });

    for (final kind in [
      ReportTargetKind.photo,
      ReportTargetKind.avatar,
      ReportTargetKind.coverPhoto,
      ReportTargetKind.event,
      ReportTargetKind.user,
      ReportTargetKind.message,
      ReportTargetKind.platform,
    ]) {
      testWidgets('the image-rights question for ${kind.name}', (tester) async {
        await startEnv(tester, member);
        await pumpSafety(
          tester,
          _path(
            kind,
            targetId: kind == ReportTargetKind.platform ? null : 't-1',
          ),
          size: tallPhone,
        );
        final isImage = {
          ReportTargetKind.photo,
          ReportTargetKind.avatar,
          ReportTargetKind.coverPhoto,
        }.contains(kind);
        // Another category: never asked.
        await _choose(tester, 'Other');
        expect(find.text(l10n.reportFormDepicted), findsNothing);
        // R13 on an image: the checkbox; on anything else: not (S5 step 1).
        await _choose(tester, 'My image is published without consent');
        expect(
          find.text(l10n.reportFormDepicted),
          isImage ? findsOneWidget : findsNothing,
        );
        expect(find.byType(KezinSwitch), findsNothing);
      });
    }

    testWidgets('a ticked image-rights box files is_depicted_person and the '
        'acknowledgment says the photo is hidden', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(
        tester,
        _path(ReportTargetKind.photo, targetId: 'media-7'),
        size: tallPhone,
      );
      await _choose(tester, 'My image is published without consent');
      await tester.tap(find.text(l10n.reportFormDepicted));
      await enterIn(tester, KezinTextArea, _longEnough);
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      expect(server.reportsFiled.single.isDepictedPerson, isTrue);
      expect(find.textContaining(l10n.reportSentPhotoHidden), findsOneWidget);
    });

    testWidgets('an unticked image-rights box is a normal report (spec 111.7 '
        'D1)', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(
        tester,
        _path(ReportTargetKind.photo, targetId: 'media-7'),
        size: tallPhone,
      );
      await _choose(tester, 'My image is published without consent');
      await enterIn(tester, KezinTextArea, _longEnough);
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      expect(server.reportsFiled.single.isDepictedPerson, isFalse);
      expect(find.textContaining(l10n.reportSentPhotoHidden), findsNothing);
    });
  });

  group('required fields and the submit button', () {
    testWidgets('submit needs a category and 20 to 1000 characters (A2)', (
      tester,
    ) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      expect(_submitEnabled(tester, l10n), isFalse);
      await enterIn(tester, KezinTextArea, _longEnough);
      expect(_submitEnabled(tester, l10n), isFalse, reason: 'no category');
      await _choose(tester, 'Spam');
      expect(_submitEnabled(tester, l10n), isTrue);
      await enterIn(tester, KezinTextArea, 'too short');
      expect(_submitEnabled(tester, l10n), isFalse);
      expect(find.text(l10n.reportFormCommentTooShort), findsOneWidget);
      await enterIn(tester, KezinTextArea, '   ${' ' * 30}x   ');
      expect(_submitEnabled(tester, l10n), isFalse, reason: 'only spaces');
      await enterIn(tester, KezinTextArea, longText('word ', 1000));
      expect(_submitEnabled(tester, l10n), isTrue);
    });

    testWidgets('"happened offline" needs its date before submit (A2)', (
      tester,
    ) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      await _fillValid(tester, l10n);
      await tester.tap(find.text(l10n.reportFormOffline));
      await tester.pump();
      expect(find.byType(KezinDateField), findsOneWidget);
      expect(find.text(l10n.reportFormNoteOffline), findsOneWidget);
      expect(_submitEnabled(tester, l10n), isFalse);
      await tester.tap(find.text(l10n.reportFormOffline));
      await tester.pump();
      expect(find.byType(KezinDateField), findsNothing);
      expect(_submitEnabled(tester, l10n), isTrue);
    });

    testWidgets('cancel sends nothing', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      await _fillValid(tester, l10n);
      await tester.tap(buttonLabelled(l10n.reportFormCancel));
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeReportsRemoteDataSource.createOp),
        0,
      );
      expect(server.reportsFiled, isEmpty);
    });
  });

  group('sending', () {
    testWidgets('a sent report shows the case number and a deadline 20 days '
        'ahead (S1 step 3, AC1)', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      await _fillValid(
        tester,
        l10n,
        category: 'Sexual-purpose or dating event',
      );
      await tester.tap(find.text(l10n.reportFormContact));
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      expect(find.byType(KezinReportForm), findsNothing);
      expect(find.text(l10n.reportSentTitle), findsOneWidget);
      final due = server.cases.values.last.dueAt;
      expect(
        due.difference(server.cases.values.last.createdAt),
        const Duration(days: 20),
      );
      expect(find.textContaining('KZ-2026-'), findsOneWidget);
      final body = server.reportsFiled.single;
      expect(body.contactAllowed, isTrue);
      expect(body.happenedOffline, isFalse);
      expect(body.targetId, 'target-1');
    });

    testWidgets('the same target and category again shows the existing case '
        'number (A3, AC4)', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      await _fillValid(tester, l10n);
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      final first = server.cases.values.last.caseNumber;
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      await _fillValid(tester, l10n);
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      expect(find.text(l10n.reportSentExistingTitle), findsOneWidget);
      expect(find.textContaining(first), findsOneWidget);
      expect(server.cases.length, 1, reason: 'no duplicate case');
    });

    testWidgets('an also-block report blocks the author after the receipt', (
      tester,
    ) async {
      await startEnv(tester, member);
      server.seedPerson('user-9', 'Aigerim');
      await pumpSafety(
        tester,
        _path(
          ReportTargetKind.message,
          authorId: 'user-9',
          authorName: 'Aigerim',
        ),
        size: tallPhone,
      );
      await _fillValid(tester, l10n);
      await tester.tap(find.text(l10n.reportFormAlsoBlock));
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      expect(server.blockEntries.map((e) => e.blockedUser.userId), ['user-9']);
      expect(find.textContaining(l10n.reportSentBlocked), findsOneWidget);
    });

    testWidgets('without "Also block" nobody is blocked (R6: a report is not '
        'a block)', (tester) async {
      await startEnv(tester, member);
      server.seedPerson('user-9', 'Aigerim');
      await pumpSafety(
        tester,
        _path(
          ReportTargetKind.message,
          authorId: 'user-9',
          authorName: 'Aigerim',
        ),
        size: tallPhone,
      );
      await _fillValid(tester, l10n);
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      expect(server.blockEntries, isEmpty);
    });

    testWidgets('no network queues the report; the acknowledgment waits for '
        'the server (A4)', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      await _fillValid(tester, l10n);
      FakeCallControl.instance.failNextOffline(
        FakeReportsRemoteDataSource.createOp,
      );
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      expect(find.text(l10n.reportSentTitle), findsNothing);
      expect(server.cases, isEmpty);
      final queued = await sl<PendingReportsStore>().readAll();
      expect(queued.getOrElse(() => []), hasLength(1));
      expect(find.text(l10n.reportFormQueued), findsOneWidget);
    });

    for (final failure in [
      (code: 'CANNOT_REPORT_OWN_CONTENT', status: 403),
      (code: 'REPORT_TARGET_NOT_FOUND', status: 404),
      (code: 'REPORT_CATEGORY_NOT_ALLOWED', status: 422),
      (code: 'SOMETHING_ELSE', status: 500),
    ]) {
      testWidgets('a refusal ${failure.code} shows a localized snackbar and '
          'keeps the form', (tester) async {
        await startEnv(tester, member);
        await pumpSafety(
          tester,
          _path(ReportTargetKind.event),
          size: tallPhone,
        );
        await _fillValid(tester, l10n);
        FakeCallControl.instance.failNext(
          FakeReportsRemoteDataSource.createOp,
          statusCode: failure.status,
          errorCode: failure.code,
        );
        await tester.tap(_submit(l10n));
        await settleClient(tester);
        final expected = switch (failure.code) {
          'CANNOT_REPORT_OWN_CONTENT' => l10n.reportFormErrorOwnContent,
          'REPORT_TARGET_NOT_FOUND' => l10n.reportFormErrorTargetNotFound,
          'REPORT_CATEGORY_NOT_ALLOWED' => l10n.reportFormErrorCategory,
          _ => l10n.reportFormErrorGeneric,
        };
        expect(find.text(expected), findsOneWidget);
        expect(find.byType(KezinReportForm), findsOneWidget);
        expect(find.text(l10n.reportSentTitle), findsNothing);
      });
    }
  });

  group('screenshots', () {
    testWidgets('add, list, remove, and at three the add action is gone', (
      tester,
    ) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      sl<FakeEvidencePicker>().next = [
        FakeEvidencePicker.photo('a.jpg'),
        FakeEvidencePicker.photo('b.jpg'),
      ];
      await tester.tap(find.text(l10n.reportFormScreenshots));
      await settleClient(tester);
      expect(find.text('a.jpg'), findsOneWidget);
      expect(find.text('b.jpg'), findsOneWidget);
      expect(sl<FakeEvidencePicker>().opened, [3]);
      sl<FakeEvidencePicker>().next = [
        FakeEvidencePicker.photo('c.jpg'),
        FakeEvidencePicker.photo('d.jpg'),
      ];
      await tester.tap(find.text(l10n.reportFormScreenshots));
      await settleClient(tester);
      expect(find.text('c.jpg'), findsOneWidget);
      expect(find.text('d.jpg'), findsNothing, reason: 'at most three');
      expect(find.text(l10n.reportFormScreenshots), findsNothing);
      await tester.tap(find.text(l10n.reportFormScreenshotRemove(1)));
      await tester.pump();
      expect(find.text('a.jpg'), findsNothing);
      expect(find.text(l10n.reportFormScreenshots), findsOneWidget);
    });

    testWidgets('a cancelled picker changes nothing', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      sl<FakeEvidencePicker>().next = [];
      await tester.tap(find.text(l10n.reportFormScreenshots));
      await settleClient(tester);
      expect(find.text(l10n.reportFormScreenshotRemove(1)), findsNothing);
    });

    testWidgets('the screenshots upload with the submit; the file is on the '
        'server and the case is created', (tester) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      await tester.tap(find.text(l10n.reportFormScreenshots));
      await settleClient(tester);
      await _fillValid(tester, l10n);
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      final calls = FakeCallControl.instance;
      expect(calls.calls(FakeEvidenceRemoteDataSource.createUploadOp), 1);
      expect(calls.calls(FakeEvidenceRemoteDataSource.putBytesOp), 1);
      expect(calls.calls(FakeEvidenceRemoteDataSource.completeUploadOp), 1);
      expect(server.reportsFiled.single.evidenceMediaIds, ['media-1']);
    });

    testWidgets('a file over 5 MB is refused: snackbar, form and file kept', (
      tester,
    ) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      sl<FakeEvidencePicker>().next = [
        FakeEvidencePicker.photo('huge.jpg', bytes: 5 * 1024 * 1024 + 1),
      ];
      await tester.tap(find.text(l10n.reportFormScreenshots));
      await settleClient(tester);
      await _fillValid(tester, l10n);
      await tester.tap(_submit(l10n));
      await settleClient(tester);
      expect(find.text(l10n.reportFormErrorGeneric), findsOneWidget);
      expect(server.reportsFiled, isEmpty);
      expect(find.text('huge.jpg'), findsOneWidget);
    });
  });

  group('loading shows on the button that started the action', () {
    Future<void> prepare(WidgetTester tester, {bool withFile = false}) async {
      await startEnv(tester, member);
      await pumpSafety(tester, _path(ReportTargetKind.event), size: tallPhone);
      if (withFile) {
        await tester.tap(find.text(l10n.reportFormScreenshots));
        await settleClient(tester);
      }
      await _fillValid(tester, l10n);
    }

    testWidgets('submit report that succeeds', (tester) async {
      await prepare(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _submit(l10n),
        operation: FakeReportsRemoteDataSource.createOp,
      );
      expect(find.text(l10n.reportSentTitle), findsOneWidget);
    });

    testWidgets('submit report that fails', (tester) async {
      await prepare(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _submit(l10n),
        operation: FakeReportsRemoteDataSource.createOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(KezinReportForm), findsOneWidget);
    });

    testWidgets('evidence upload progress is the loading of submit: success', (
      tester,
    ) async {
      await prepare(tester, withFile: true);
      await expectActionLoadsOnItsButton(
        tester,
        button: _submit(l10n),
        operation: FakeEvidenceRemoteDataSource.putBytesOp,
      );
      expect(find.text(l10n.reportSentTitle), findsOneWidget);
    });

    testWidgets('evidence upload progress is the loading of submit: failure', (
      tester,
    ) async {
      await prepare(tester, withFile: true);
      await expectActionLoadsOnItsButton(
        tester,
        button: _submit(l10n),
        operation: FakeEvidenceRemoteDataSource.createUploadOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(KezinReportForm), findsOneWidget);
    });

    testWidgets('add screenshots shows no spinner and no request', (
      tester,
    ) async {
      await prepare(tester);
      FakeCallControl.instance.hold(FakeEvidencePicker.pickOp);
      await tester.tap(find.text(l10n.reportFormScreenshots));
      await tester.pump(const Duration(milliseconds: 100));
      expect(findProgressWidgets(), findsNothing);
      expect(findLoadingActions(), findsNothing);
      FakeCallControl.instance.release(FakeEvidencePicker.pickOp);
      await settleClient(tester);
    });
  });

  group('screen states', () {
    testWidgets(
      'offline categories: offline state, Retry loads on its button',
      (tester) async {
        await startEnv(tester, member);
        FakeCallControl.instance.failNextOffline(
          FakeReportsRemoteDataSource.categoriesOp,
        );
        await pumpSafety(tester, _path(ReportTargetKind.event));
        expect(find.text(l10n.reportFormOfflineTitle), findsOneWidget);
        expect(find.byType(KezinReportForm), findsNothing);
        await expectActionLoadsOnItsButton(
          tester,
          button: buttonLabelled(l10n.reportFormRetry),
          operation: FakeReportsRemoteDataSource.categoriesOp,
        );
        expect(find.byType(KezinReportForm), findsOneWidget);
      },
    );

    testWidgets('a failed retry keeps the error', (tester) async {
      await startEnv(tester, member);
      FakeCallControl.instance.failNext(
        FakeReportsRemoteDataSource.categoriesOp,
      );
      await pumpSafety(tester, _path(ReportTargetKind.event));
      expect(find.text(l10n.reportFormErrorTitle), findsOneWidget);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.reportFormRetry),
        operation: FakeReportsRemoteDataSource.categoriesOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.reportFormErrorTitle), findsOneWidget);
    });

    testWidgets('a guest reaching the route gets no form (the server answers '
        '401; the app guard sends guests to the complaint channel)', (
      tester,
    ) async {
      await startEnv(tester, guest);
      await pumpSafety(tester, _path(ReportTargetKind.event));
      expect(find.byType(KezinReportForm), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('report form with long texts', (tester, layout) async {
      await startEnv(tester, member);
      server.seedPerson('user-9', 'Aigerim');
      await layout.pump(
        tester,
        routes: clientSafetyRoutes,
        path: _path(
          ReportTargetKind.message,
          subject: longText('Very long event title ', 120),
          authorId: 'user-9',
          authorName: longText('Aigerim-Zhumabekova ', 60),
        ),
      );
      expect(find.byType(KezinReportForm), findsOneWidget);
    });
  });
}
