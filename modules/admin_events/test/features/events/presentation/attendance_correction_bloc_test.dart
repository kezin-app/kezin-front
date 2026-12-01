import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/domain/usecases/create_attendance_correction_use_case.dart';
import 'package:admin_events/src/features/events/presentation/blocs/attendance_correction/attendance_correction_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/event_fixtures.dart';

class _MockCreate extends Mock implements CreateAttendanceCorrectionUseCase {}

const _request = AttendanceCorrectionRequest(
  eventId: 'event-1',
  userId: 'user-1',
  action: AttendanceCorrectionAction.add,
  reason: 'The Organizer confirmed by message.',
);

void main() {
  late _MockCreate create;

  setUpAll(() => registerFallbackValue(_request));

  setUp(() => create = _MockCreate());

  blocTest<AttendanceCorrectionBloc, AttendanceCorrectionState>(
    'a saved correction carries the tab the server answered with',
    build: () {
      when(() => create(any())).thenAnswer(
        (_) async => Right(
          eventAttendance(status: EventRecordingStatus.recorded),
        ),
      );
      return AttendanceCorrectionBloc(create);
    },
    act: (bloc) => bloc.add(const AttendanceCorrectionSubmittedEvent(_request)),
    expect: () => [
      isA<AttendanceCorrectionState>().having(
        (s) => s.status.isLoading,
        'loading',
        true,
      ),
      isA<AttendanceCorrectionState>().having(
        (s) => s.saved?.recordingStatus,
        'saved',
        EventRecordingStatus.recorded,
      ),
    ],
    verify: (_) => verify(() => create(_request)).called(1),
  );

  blocTest<AttendanceCorrectionBloc, AttendanceCorrectionState>(
    "a refusal is the state's failure and saves nothing",
    build: () {
      when(() => create(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 409,
            errorCode: 'ATTENDANCE_RECORD_ALREADY_EXISTS',
            details: FailureDetails(statusCode: 409),
          ),
        ),
      );
      return AttendanceCorrectionBloc(create);
    },
    act: (bloc) => bloc.add(const AttendanceCorrectionSubmittedEvent(_request)),
    expect: () => [
      isA<AttendanceCorrectionState>().having(
        (s) => s.status.isLoading,
        'loading',
        true,
      ),
      isA<AttendanceCorrectionState>()
          .having((s) => s.failure, 'failure', isNotNull)
          .having((s) => s.saved, 'saved', isNull),
    ],
  );

  blocTest<AttendanceCorrectionBloc, AttendanceCorrectionState>(
    'a second tap while one runs is ignored',
    build: () {
      when(() => create(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return Right(eventAttendance());
      });
      return AttendanceCorrectionBloc(create);
    },
    act: (bloc) => bloc
      ..add(const AttendanceCorrectionSubmittedEvent(_request))
      ..add(const AttendanceCorrectionSubmittedEvent(_request)),
    wait: const Duration(milliseconds: 50),
    verify: (_) => verify(() => create(any())).called(1),
  );

  blocTest<AttendanceCorrectionBloc, AttendanceCorrectionState>(
    'a reset forgets the last result',
    build: () => AttendanceCorrectionBloc(create),
    seed: () => AttendanceCorrectionState(
      status: const StateStatus.success(),
      saved: eventAttendance(),
    ),
    act: (bloc) => bloc.add(const AttendanceCorrectionResetEvent()),
    expect: () => [const AttendanceCorrectionState()],
  );
}
