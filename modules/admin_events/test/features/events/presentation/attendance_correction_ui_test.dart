import 'package:admin_events/admin_events.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_attendance_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/events_ui_harness.dart';
import 'attendance_ui_matrix_test.dart' show pumpAttendance;

const _get = FakeAttendanceRemoteDataSource.getOp;
const _correct = FakeAttendanceRemoteDataSource.correctOp;
const _caseId = '20000000-0000-4000-8000-000000000001';
const _reason = 'The Organizer confirmed by message that this person came.';

AdminEventsLocalizations _l10n(Locale locale) =>
    lookupAdminEventsLocalizations(locale);

Finder _dialog() => find.byType(KezinDialog<bool>);

/// A button of the open dialog (the rows have buttons with the same label).
Finder _inDialog(String label) => find.descendant(
  of: _dialog(),
  matching: find.widgetWithText(KezinButton, label),
);

Future<void> _openDialog(
  WidgetTester tester,
  String rowLabel, {
  int index = 0,
}) async {
  await tester.tap(find.widgetWithText(KezinButton, rowLabel).at(index));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _writeReason(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(of: _dialog(), matching: find.byType(EditableText)),
    text,
  );
  await tester.pump();
}

Finder _recordingStatus(String label) => find.descendant(
  of: find.byType(KezinCaseFacts),
  matching: find.text(label),
);

/// Adding and removing an attendance record after the window (BRQ-13 S7
/// steps 2-4, R13, A19, A21, A22, AC15-AC17, BRQ-06 R3, R5).
void main() {
  group('the dialog', () {
    testWidgets('Add opens a dialog with a required reason field', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
      );
      final l10n = _l10n(const Locale('en'));
      await _openDialog(tester, l10n.attendanceAdd);
      expect(_dialog(), findsOneWidget);
      expect(find.text(l10n.attendanceAddTitle('Timur B.')), findsOneWidget);
      expect(find.byType(KezinTextArea), findsOneWidget);
      expect(_inDialog(l10n.attendanceAdd), findsOneWidget);
      expect(_inDialog(l10n.attendanceCancel), findsOneWidget);
    });

    testWidgets('Remove opens a dialog titled for the person', (tester) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.admin,
        id: FakeEventSeed.oneRecord,
      );
      final l10n = _l10n(const Locale('en'));
      await _openDialog(tester, l10n.attendanceRemove);
      expect(find.text(l10n.attendanceRemoveTitle('Timur B.')), findsOne);
      expect(find.text(l10n.attendanceRemoveDescription), findsOneWidget);
    });

    for (final reason in ['', '   ', 'abc']) {
      testWidgets(
        'a reason of "${reason.trim()}" is refused, no request (A19)',
        (
          tester,
        ) async {
          await pumpAttendance(
            tester,
            role: AdminStaffRole.moderator,
            id: FakeEventSeed.notRecorded,
          );
          final l10n = _l10n(const Locale('en'));
          await _openDialog(tester, l10n.attendanceAdd);
          await _writeReason(tester, reason);
          await tester.tap(_inDialog(l10n.attendanceAdd));
          await tester.pump();
          expect(find.text(l10n.attendanceCorrectionReasonError), findsOne);
          expect(_dialog(), findsOneWidget);
          expect(FakeCallControl.instance.calls(_correct), 0);
          expect(
            find.widgetWithText(KezinButton, l10n.attendanceRemove),
            findsNothing,
            reason: 'nothing changed',
          );
        },
      );
    }

    testWidgets('Cancel closes the dialog and changes nothing', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
      );
      final l10n = _l10n(const Locale('en'));
      await _openDialog(tester, l10n.attendanceAdd);
      await _writeReason(tester, _reason);
      await tester.tap(_inDialog(l10n.attendanceCancel));
      await settleAdmin(tester);
      expect(_dialog(), findsNothing);
      expect(FakeCallControl.instance.calls(_correct), 0);
      expect(
        find.widgetWithText(KezinButton, l10n.attendanceAdd),
        findsNWidgets(5),
      );
      expect(_recordingStatus(l10n.eventRecordingNotRecorded), findsOne);
    });

    testWidgets('the dialog opens clean after an earlier one was cancelled', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
      );
      final l10n = _l10n(const Locale('en'));
      await _openDialog(tester, l10n.attendanceAdd);
      await _writeReason(tester, _reason);
      await tester.tap(_inDialog(l10n.attendanceCancel));
      await settleAdmin(tester);
      await _openDialog(tester, l10n.attendanceAdd, index: 1);
      expect(find.text(_reason), findsNothing);
      expect(find.text(l10n.attendanceAddTitle('Ainur Z.')), findsOneWidget);
    });
  });

  group('saving', () {
    testWidgets(
      'AC15: adding the first record makes the event recorded and logs it',
      (tester) async {
        await pumpAttendance(
          tester,
          role: AdminStaffRole.moderator,
          id: FakeEventSeed.notRecorded,
        );
        final l10n = _l10n(const Locale('en'));
        expect(_recordingStatus(l10n.eventRecordingNotRecorded), findsOne);
        await _openDialog(tester, l10n.attendanceAdd);
        await _writeReason(tester, _reason);
        await tester.tap(_inDialog(l10n.attendanceAdd));
        await settleAdmin(tester);
        expect(FakeCallControl.instance.calls(_correct), 1);
        expect(_dialog(), findsNothing);
        expect(snackbarSaying(l10n.attendanceAddedSnackbar), findsOneWidget);
        expect(_recordingStatus(l10n.eventRecordingRecorded), findsOne);
        expect(
          find.widgetWithText(KezinButton, l10n.attendanceRemove),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(KezinButton, l10n.attendanceAdd),
          findsNWidgets(4),
        );
        expect(find.textContaining(_reason), findsOneWidget);
        expect(find.text(l10n.attendanceMethodModerator), findsWidgets);
        expect(FakeCallControl.instance.calls(_get), 2);
      },
    );

    testWidgets(
      'AC17: removing the last participant record makes the event not '
      'recorded',
      (tester) async {
        await pumpAttendance(
          tester,
          role: AdminStaffRole.admin,
          id: FakeEventSeed.oneRecord,
        );
        final l10n = _l10n(const Locale('en'));
        expect(_recordingStatus(l10n.eventRecordingRecorded), findsOne);
        await _openDialog(tester, l10n.attendanceRemove);
        await _writeReason(tester, _reason);
        await tester.tap(_inDialog(l10n.attendanceRemove));
        await settleAdmin(tester);
        expect(snackbarSaying(l10n.attendanceRemovedSnackbar), findsOne);
        expect(_recordingStatus(l10n.eventRecordingNotRecorded), findsOne);
        expect(
          find.widgetWithText(KezinButton, l10n.attendanceRemove),
          findsNothing,
        );
        expect(
          find.widgetWithText(KezinButton, l10n.attendanceAdd),
          findsNWidgets(3),
        );
        // A22: the Organizer's automatic record stays in place.
        expect(find.text(l10n.attendanceAuthorLocked), findsOneWidget);
        expect(find.textContaining(l10n.attendanceCorrectionRemoved), findsOne);
      },
    );

    testWidgets('a correction opened from a case carries the case', (
      tester,
    ) async {
      final router = await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
        caseId: _caseId,
      );
      final l10n = _l10n(const Locale('en'));
      expect(find.text(l10n.attendanceFromCaseTitle), findsOneWidget);
      await _openDialog(tester, l10n.attendanceAdd);
      expect(find.text(l10n.attendanceLinkedToCase), findsOneWidget);
      await _writeReason(tester, _reason);
      await tester.tap(_inDialog(l10n.attendanceAdd));
      await settleAdmin(tester);
      expect(find.textContaining(l10n.attendanceCorrectionFromCase), findsOne);
      await tester.tap(
        find.widgetWithText(KezinButton, l10n.attendanceReturnToCase),
      );
      await tester.pump();
      expect(router.openedPaths, [AdminModerationPaths.caseOf(_caseId)]);
    });

    testWidgets('a tab opened without a case has no case banner', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
      );
      final l10n = _l10n(const Locale('en'));
      expect(find.text(l10n.attendanceFromCaseTitle), findsNothing);
      await _openDialog(tester, l10n.attendanceAdd);
      expect(find.text(l10n.attendanceLinkedToCase), findsNothing);
    });

    testWidgets('a reload that fails after a save keeps the tab', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
      );
      final l10n = _l10n(const Locale('en'));
      await _openDialog(tester, l10n.attendanceAdd);
      await _writeReason(tester, _reason);
      FakeCallControl.instance.failNext(_get);
      await tester.tap(_inDialog(l10n.attendanceAdd));
      await settleAdmin(tester);
      expect(snackbarSaying(l10n.eventsError), findsOneWidget);
      expect(find.byType(KezinAttendanceTable), findsOneWidget);
      expect(find.text(l10n.attendanceErrorTitle), findsNothing);
    });
  });

  group('refused by the server', () {
    final staysInDialog = {
      'ATTENDANCE_AUTHOR_RECORD_LOCKED (A22)': (
        409,
        'ATTENDANCE_AUTHOR_RECORD_LOCKED',
        (AdminEventsLocalizations l) => l.attendanceErrorAuthorLocked,
      ),
      'ADMIN_CASE_LINK_INVALID': (
        422,
        'ADMIN_CASE_LINK_INVALID',
        (AdminEventsLocalizations l) => l.attendanceErrorCaseLinkInvalid,
      ),
      'an unknown error': (
        500,
        'INTERNAL_ERROR',
        (AdminEventsLocalizations l) => l.attendanceCorrectionError,
      ),
    };
    for (final MapEntry(key: name, value: spec) in staysInDialog.entries) {
      testWidgets('$name stays in the dialog and says why', (tester) async {
        await pumpAttendance(
          tester,
          role: AdminStaffRole.moderator,
          id: FakeEventSeed.notRecorded,
        );
        final l10n = _l10n(const Locale('en'));
        await _openDialog(tester, l10n.attendanceAdd);
        await _writeReason(tester, _reason);
        FakeCallControl.instance.failNext(
          _correct,
          statusCode: spec.$1,
          errorCode: spec.$2,
        );
        await tester.tap(_inDialog(l10n.attendanceAdd));
        await settleAdmin(tester);
        expect(_dialog(), findsOneWidget);
        expect(find.text(spec.$3(l10n)), findsOneWidget);
        expect(find.text(l10n.attendanceCorrectionErrorTitle), findsOne);
        // The button is usable again: a retry sends a second request.
        await tester.tap(_inDialog(l10n.attendanceAdd));
        await settleAdmin(tester);
        expect(FakeCallControl.instance.calls(_correct), 2);
        expect(_dialog(), findsNothing);
      });
    }

    testWidgets('a reason error from the server shows on the field', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
      );
      final l10n = _l10n(const Locale('en'));
      await _openDialog(tester, l10n.attendanceAdd);
      await _writeReason(tester, _reason);
      FakeCallControl.instance.failNext(
        _correct,
        statusCode: 422,
        errorCode: 'ATTENDANCE_CORRECTION_REASON_REQUIRED',
      );
      await tester.tap(_inDialog(l10n.attendanceAdd));
      await settleAdmin(tester);
      expect(_dialog(), findsOneWidget);
      expect(find.text(l10n.attendanceCorrectionReasonError), findsOne);
      expect(find.text(l10n.attendanceCorrectionErrorTitle), findsNothing);
    });

    final stale = {
      'ATTENDANCE_RECORD_ALREADY_EXISTS': (
        409,
        (AdminEventsLocalizations l) => l.attendanceErrorAlreadyExists,
      ),
      'ATTENDANCE_RECORD_NOT_FOUND': (
        404,
        (AdminEventsLocalizations l) => l.attendanceErrorRecordNotFound,
      ),
      'ATTENDANCE_CORRECTION_WINDOW_OPEN': (
        409,
        (AdminEventsLocalizations l) => l.attendanceErrorWindowOpen,
      ),
      'ATTENDANCE_USER_NOT_PARTICIPANT (BRQ-06 R3)': (
        422,
        (AdminEventsLocalizations l) => l.attendanceErrorNotParticipant,
      ),
    };
    for (final MapEntry(key: name, value: spec) in stale.entries) {
      testWidgets('$name closes the dialog, reloads and says why', (
        tester,
      ) async {
        await pumpAttendance(
          tester,
          role: AdminStaffRole.moderator,
          id: FakeEventSeed.notRecorded,
        );
        final l10n = _l10n(const Locale('en'));
        await _openDialog(tester, l10n.attendanceAdd);
        await _writeReason(tester, _reason);
        FakeCallControl.instance.failNext(
          _correct,
          statusCode: spec.$1,
          errorCode: name.split(' ').first,
        );
        await tester.tap(_inDialog(l10n.attendanceAdd));
        await settleAdmin(tester);
        expect(_dialog(), findsNothing);
        expect(snackbarSaying(spec.$2(l10n)), findsOneWidget);
        expect(FakeCallControl.instance.calls(_get), 2);
      });
    }

    testWidgets('a 403 for a role the server refuses says so in the dialog', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
      );
      final l10n = _l10n(const Locale('en'));
      await _openDialog(tester, l10n.attendanceAdd);
      await _writeReason(tester, _reason);
      FakeCallControl.instance.failNext(
        _correct,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await tester.tap(_inDialog(l10n.attendanceAdd));
      await settleAdmin(tester);
      expect(_dialog(), findsOneWidget);
      expect(find.text(l10n.eventsErrorForbidden), findsOneWidget);
    });
  });

  group('loading on the button', () {
    for (final failure in <({int statusCode, String errorCode})?>[
      null,
      (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    ]) {
      final what = failure == null ? 'success' : 'failure';
      for (final remove in [false, true]) {
        testWidgets(
          '${remove ? 'Remove' : 'Add'} record in the dialog loads on its own '
          'button ($what)',
          (tester) async {
            await pumpAttendance(
              tester,
              role: AdminStaffRole.moderator,
              id: remove ? FakeEventSeed.oneRecord : FakeEventSeed.notRecorded,
            );
            final l10n = _l10n(const Locale('en'));
            final label = remove ? l10n.attendanceRemove : l10n.attendanceAdd;
            await _openDialog(tester, label);
            await _writeReason(tester, _reason);
            await expectActionLoadsOnItsButton(
              tester,
              button: _inDialog(label),
              operation: _correct,
              failWith: failure,
            );
          },
        );
      }
    }

    testWidgets('while it saves the reason field and Cancel are disabled', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.notRecorded,
      );
      final l10n = _l10n(const Locale('en'));
      await _openDialog(tester, l10n.attendanceAdd);
      await _writeReason(tester, _reason);
      FakeCallControl.instance.hold(_correct);
      await tester.tap(_inDialog(l10n.attendanceAdd));
      await tester.pump(const Duration(milliseconds: 50));
      final cancel = tester.widget<KezinButton>(
        _inDialog(l10n.attendanceCancel),
      );
      expect(cancel.onPressed, isNull);
      FakeCallControl.instance.release(_correct);
      await settleAdmin(tester);
    });
  });

  group('layout', () {
    for (final locale in uiLocales) {
      for (final remove in [false, true]) {
        testWidgets(
          'the ${remove ? 'remove' : 'add'} dialog with an error lays out in '
          '${locale.languageCode}',
          (tester) async {
            await pumpAttendance(
              tester,
              role: AdminStaffRole.admin,
              id: remove ? FakeEventSeed.oneRecord : FakeEventSeed.notRecorded,
              locale: locale,
              caseId: _caseId,
            );
            final l10n = _l10n(locale);
            final label = remove ? l10n.attendanceRemove : l10n.attendanceAdd;
            await _openDialog(tester, label);
            await _writeReason(tester, _reason);
            FakeCallControl.instance.failNext(_correct);
            await tester.tap(_inDialog(label));
            await settleAdmin(tester);
            expect(_dialog(), findsOneWidget);
            expect(find.text(l10n.attendanceCorrectionError), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
