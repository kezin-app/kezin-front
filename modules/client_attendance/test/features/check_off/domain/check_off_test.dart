import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/features/check_off/domain/entities/roster_view.dart';
import 'package:client_attendance/src/features/check_off/domain/rules/check_off_change.dart';
import 'package:client_attendance/src/features/check_off/domain/usecases/save_check_off_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements AttendanceRepository {}

RosterItem _row(
  String id, {
  bool attended = false,
  bool organizer = false,
  bool editable = true,
  Set<String> methods = const {},
}) => RosterItem(
  userId: id,
  displayName: id,
  isOrganizer: organizer,
  attended: attended || organizer,
  locked: organizer,
  editable: editable && !organizer,
  methods: organizer ? const {'author'} : methods,
);

OrganizerAttendanceSummary _summary(int marked, int total) =>
    OrganizerAttendanceSummary(
      markedCount: marked,
      totalCount: total,
      phase: CheckOffPhase.marking,
      recordingStatus: RecordingStatus.pending,
      checkOffOpensAt: DateTime.utc(2026, 12, 6, 3),
      checkOffClosesAt: DateTime.utc(2026, 12, 7, 8),
    );

void main() {
  final items = [
    _row('org', organizer: true),
    _row('a'),
    _row('b', attended: true, methods: {'qr'}),
    _row('c', attended: true, methods: {'checkoff'}),
    _row('d', editable: false),
  ];

  group('diffCheckOff', () {
    test('ticks and unticks what changed; '
        'the Organizer and read-only rows never change', () {
      final change = diffCheckOff(items, {'org', 'a', 'd'});

      expect(change.mark, ['a']);
      expect(change.unmark, ['b', 'c']);
    });

    test('removing a record made by a scan needs the confirmation', () {
      expect(diffCheckOff(items, {'org', 'b', 'c'}).removesQrRecord, isFalse);
      expect(diffCheckOff(items, {'org', 'c'}).removesQrRecord, isTrue);
    });

    test('nothing changed is an empty change', () {
      expect(diffCheckOff(items, attendedIds(items)).isEmpty, isTrue);
    });
  });

  test('applyCheckOff merges methods and drops removed records', () {
    final change = diffCheckOff(items, {'org', 'b', 'a'});

    final after = applyCheckOff(items, change);

    expect(after[1].attended, isTrue);
    expect(after[1].methods, {'checkoff'});
    expect(after[2].methods, {'qr'});
    expect(after[3].attended, isFalse);
    expect(after[3].methods, isEmpty);
  });

  group('SaveCheckOffUseCase', () {
    late _MockRepository repository;
    late SaveCheckOffUseCase useCase;
    final view = RosterView(items: items, summary: _summary(3, 5));

    setUp(() {
      repository = _MockRepository();
      useCase = SaveCheckOffUseCase(repository);
    });

    test(
      'sends the change with the QR confirmation and returns the new rows',
      () async {
        when(
          () => repository.submitCheckOff(
            'event-1',
            markUserIds: ['a'],
            unmarkUserIds: ['b'],
            confirmQrRemoval: true,
          ),
        ).thenAnswer((_) async => Right(_summary(3, 5)));

        final result = await useCase(
          SaveCheckOffParams(
            eventId: 'event-1',
            current: view,
            ticked: const {'org', 'a', 'c'},
          ),
        );

        final saved = result.getOrElse(() => throw StateError('x'));
        expect(saved.items[1].attended, isTrue);
        expect(saved.items[2].attended, isFalse);
        expect(saved.summary, _summary(3, 5));
      },
    );

    test('nothing changed sends nothing', () async {
      final result = await useCase(
        SaveCheckOffParams(
          eventId: 'event-1',
          current: view,
          ticked: attendedIds(items),
        ),
      );

      expect(result, Right<Failure, RosterView>(view));
      verifyNever(
        () => repository.submitCheckOff(
          any(),
          markUserIds: any(named: 'markUserIds'),
          unmarkUserIds: any(named: 'unmarkUserIds'),
          confirmQrRemoval: any(named: 'confirmQrRemoval'),
        ),
      );
    });
  });
}
