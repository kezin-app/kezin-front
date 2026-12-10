import 'package:admin_events/admin_events.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_events/common/data/fakes/fake_event_seed.dart';
import 'package:admin_test_support/src/admin_events/features/events/data/datasources/fake_attendance_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/events_ui_harness.dart';

const _get = FakeAttendanceRemoteDataSource.getOp;
const _correct = FakeAttendanceRemoteDataSource.correctOp;

AdminEventsLocalizations _l10n(Locale locale) =>
    lookupAdminEventsLocalizations(locale);

/// Opens the card of [id] as [role] and then its Attendance tab.
Future<AdminTestRouter> pumpAttendance(
  WidgetTester tester, {
  required AdminStaffRole role,
  required String id,
  Locale locale = const Locale('en'),
  String? caseId,
  void Function()? prepare,
}) async {
  final router = await pumpEvents(
    tester,
    role: role,
    path: cardPath(id, caseId: caseId),
    locale: locale,
    prepare: prepare,
  );
  await tester.tap(find.text(_l10n(locale).eventTabAttendance));
  await settleAdmin(tester);
  return router;
}

/// One seeded event in the matrix: how its tab reads (BRQ-13 A20-A22, R13,
/// BRQ-06 4.6).
class _Tab {
  const _Tab({
    required this.name,
    required this.id,
    required this.insideWindow,
    required this.participants,
    required this.withRecord,
    required this.recording,
  });

  final String name;
  final String id;

  /// Before end + 24 h: read-only for staff (A20).
  final bool insideWindow;
  final int participants;
  final int withRecord;
  final String Function(AdminEventsLocalizations) recording;

  int get withoutRecord => participants - withRecord;
}

final _tabs = <_Tab>[
  _Tab(
    name: 'ended 30 h ago, not recorded',
    id: FakeEventSeed.notRecorded,
    insideWindow: false,
    participants: 5,
    withRecord: 0,
    recording: (l10n) => l10n.eventRecordingNotRecorded,
  ),
  _Tab(
    name: 'ended 30 h ago, one participant record',
    id: FakeEventSeed.oneRecord,
    insideWindow: false,
    participants: 3,
    withRecord: 1,
    recording: (l10n) => l10n.eventRecordingRecorded,
  ),
  _Tab(
    name: 'ended 5 days ago, recorded, an earlier moderator correction',
    id: FakeEventSeed.recorded,
    insideWindow: false,
    participants: 6,
    withRecord: 6,
    recording: (l10n) => l10n.eventRecordingRecorded,
  ),
  _Tab(
    name: 'ended 3 h ago, inside the window',
    id: FakeEventSeed.insideWindow,
    insideWindow: true,
    participants: 8,
    withRecord: 6,
    recording: (l10n) => l10n.eventRecordingPending,
  ),
  _Tab(
    name: 'published, not yet held, inside the window',
    id: FakeEventSeed.upcoming,
    insideWindow: true,
    participants: 6,
    withRecord: 0,
    recording: (l10n) => l10n.eventRecordingPending,
  ),
];

/// The Attendance tab of the event card (BRQ-13 S7 step 1, 4.2, A20, A22,
/// R13, AC16, BRQ-06 R3): staff read the Organizer's automatic record and
/// every participant's record; only Admin and Moderator change a record,
/// only after end + 24 h; Support reads only.
void main() {
  for (final locale in [const Locale('ru'), const Locale('en')]) {
    group('tab in ${locale.languageCode}', () {
      for (final tab in _tabs) {
        final roles = locale.languageCode == 'ru'
            ? allRoles
            : const [AdminStaffRole.support, AdminStaffRole.moderator];
        for (final role in roles) {
          testWidgets('${role.name} on the event ${tab.name}', (tester) async {
            await pumpAttendance(
              tester,
              role: role,
              id: tab.id,
              locale: locale,
            );
            final l10n = _l10n(locale);
            final every = allRoles.toSet();
            final editable = !tab.insideWindow;
            final correcting = editable ? correctingRoles : <AdminStaffRole>{};
            final rules = <ShownWhen<AdminStaffRole>>[
              ShownWhen(
                'the Organizer row with its automatic record',
                brq: 'BRQ-13 S7 step 1, A22',
                when: every,
                finder: () => find.text(l10n.attendanceAuthorLocked),
              ),
              ShownWhen(
                'the attendance table',
                brq: 'BRQ-13 S7 step 1, 4.2',
                when: every,
                finder: () => find.byType(KezinAttendanceTable),
              ),
              ShownWhen(
                'the recording status of the event',
                brq: 'BRQ-13 A21, BRQ-06 4.6',
                when: every,
                finder: () => find.text(tab.recording(l10n)),
              ),
              ShownWhen(
                'the read-only-until banner (inside the window)',
                brq: 'BRQ-13 A20, AC16',
                when: tab.insideWindow ? every : const {},
                finder: () => find.text(l10n.attendanceInsideWindowMessage),
              ),
              ShownWhen(
                'the role-reads-only banner',
                brq: 'BRQ-13 4.2 (Support cannot correct), R13',
                when: !tab.insideWindow ? {AdminStaffRole.support} : const {},
                finder: () => find.text(l10n.attendanceRoleReadOnlyMessage),
              ),
              ShownWhen(
                'the Actions column',
                brq: 'BRQ-13 R13, A20',
                when: correcting,
                finder: () => find.text(l10n.attendanceColumnActions),
              ),
              ShownWhen(
                'the Add record buttons',
                brq: 'BRQ-13 R13, S7 step 2',
                when: tab.withoutRecord > 0 ? correcting : const {},
                finder: () =>
                    find.widgetWithText(KezinButton, l10n.attendanceAdd),
              ),
              ShownWhen(
                'the Remove record buttons',
                brq: 'BRQ-13 R13, S7 step 3',
                when: tab.withRecord > 0 ? correcting : const {},
                finder: () =>
                    find.widgetWithText(KezinButton, l10n.attendanceRemove),
              ),
              ShownWhen(
                'the not-available state',
                brq: 'BRQ-13 4.2 (every role reads the tab)',
                when: const {},
                finder: () => find.byType(AdminNotAvailableState),
              ),
            ];
            expectShownWhen(rules, role);
            // Exactly one control per participant; never one for the
            // Organizer's automatic record (A22) or a non-participant (BRQ-06
            // R3): the table lists the participants only.
            expect(
              find.widgetWithText(KezinButton, l10n.attendanceAdd),
              correcting.contains(role)
                  ? findsNWidgets(tab.withoutRecord)
                  : findsNothing,
            );
            expect(
              find.widgetWithText(KezinButton, l10n.attendanceRemove),
              correcting.contains(role)
                  ? findsNWidgets(tab.withRecord)
                  : findsNothing,
            );
            // R6: nothing edits or deletes a correction entry.
            final allowed = {
              l10n.attendanceAdd,
              l10n.attendanceRemove,
              l10n.eventRefresh,
              l10n.eventBack,
              l10n.eventOpenOrganizer,
              l10n.eventOpenReviewCase,
              l10n.eventOpenCase,
            };
            for (final element in find.byType(KezinButton).evaluate()) {
              final label = (element.widget as KezinButton).label;
              expect(allowed, contains(label), reason: '"$label"');
            }
            expect(FakeCallControl.instance.calls(_correct), 0);
            expect(tester.takeException(), isNull);
          });
        }
      }
    });
  }

  group('corrections shown in the log', () {
    testWidgets('an earlier correction shows its action, actor and reason', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.support,
        id: FakeEventSeed.recorded,
      );
      final l10n = _l10n(const Locale('en'));
      expect(
        find.textContaining(l10n.attendanceCorrectionAdded),
        findsWidgets,
      );
      expect(
        find.textContaining('The Organizer confirmed by message'),
        findsOneWidget,
      );
    });

    testWidgets('methods of automatic, QR and moderator records show', (
      tester,
    ) async {
      await pumpAttendance(
        tester,
        role: AdminStaffRole.moderator,
        id: FakeEventSeed.recorded,
      );
      final l10n = _l10n(const Locale('en'));
      expect(find.text(l10n.attendanceMethodAuthor), findsWidgets);
      expect(find.textContaining(l10n.attendanceMethodQr), findsWidgets);
      expect(find.text(l10n.attendanceMethodModerator), findsWidgets);
    });
  });

  group('event states without an attendance', () {
    testWidgets('a cancelled event has no tab and no request', (tester) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: cardPath(FakeEventSeed.cancelled),
      );
      final l10n = _l10n(const Locale('en'));
      expect(find.text(l10n.eventTabAttendance), findsNothing);
      expect(FakeCallControl.instance.calls(_get), 0);
    });

    final unavailable = {
      'a draft': FakeEventSeed.draft,
      'an event in review': FakeEventSeed.inReview,
      'a hidden event': FakeEventSeed.hidden,
    };
    for (final MapEntry(key: name, value: id) in unavailable.entries) {
      for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
        testWidgets('$name says attendance is not available (${role.name})', (
          tester,
        ) async {
          await pumpAttendance(tester, role: role, id: id);
          final l10n = _l10n(const Locale('en'));
          expect(find.text(l10n.attendanceUnavailableTitle), findsOneWidget);
          expect(find.byType(KezinAttendanceTable), findsNothing);
          expect(find.text(l10n.eventsRetry), findsNothing);
          expect(
            find.widgetWithText(KezinButton, l10n.attendanceAdd),
            findsNothing,
          );
        });
      }
    }
  });

  group('screen states', () {
    for (final role in allRoles) {
      testWidgets('${role.name}: a 403 shows only the not-available state', (
        tester,
      ) async {
        await pumpAttendance(
          tester,
          role: role,
          id: FakeEventSeed.notRecorded,
          prepare: () => FakeCallControl.instance.failNext(
            _get,
            statusCode: 403,
            errorCode: 'FORBIDDEN',
          ),
        );
        expect(find.byType(AdminNotAvailableState), findsOneWidget);
        expect(find.byType(KezinAttendanceTable), findsNothing);
      });
    }

    testWidgets('first load shows the loading indicator only', (tester) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: cardPath(FakeEventSeed.notRecorded),
      );
      FakeCallControl.instance.hold(_get);
      final l10n = _l10n(const Locale('en'));
      await tester.tap(find.text(l10n.eventTabAttendance));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(KezinAttendanceTable), findsNothing);
      expect(find.byType(KezinProgress), findsOneWidget);
      FakeCallControl.instance.release(_get);
      await settleAdmin(tester);
      expect(find.byType(KezinAttendanceTable), findsOneWidget);
    });

    testWidgets('an error shows a retry that loads the tab', (tester) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: cardPath(FakeEventSeed.notRecorded),
      );
      FakeCallControl.instance.failNext(_get);
      final l10n = _l10n(const Locale('en'));
      await tester.tap(find.text(l10n.eventTabAttendance));
      await settleAdmin(tester);
      expect(find.text(l10n.attendanceErrorTitle), findsOneWidget);
      await tester.tap(find.text(l10n.eventsRetry));
      await settleAdmin(tester);
      expect(find.byType(KezinAttendanceTable), findsOneWidget);
    });

    testWidgets('the tab reads the server once and not before it opens', (
      tester,
    ) async {
      await pumpEvents(
        tester,
        role: AdminStaffRole.admin,
        path: cardPath(FakeEventSeed.notRecorded),
      );
      expect(FakeCallControl.instance.calls(_get), 0);
      final l10n = _l10n(const Locale('en'));
      await tester.tap(find.text(l10n.eventTabAttendance));
      await settleAdmin(tester);
      expect(FakeCallControl.instance.calls(_get), 1);
    });
  });

  group('layout', () {
    for (final locale in uiLocales) {
      for (final tab in _tabs) {
        for (final role in [AdminStaffRole.admin, AdminStaffRole.support]) {
          testWidgets(
            '${role.name} on the event ${tab.name} lays out in '
            '${locale.languageCode}',
            (tester) async {
              await pumpAttendance(
                tester,
                role: role,
                id: tab.id,
                locale: locale,
              );
              expect(find.byType(KezinAttendanceTable), findsOneWidget);
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  });
}
