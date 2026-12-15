import 'package:client_attendance/src/common/data/datasources/attendance_remote_data_source.dart';
import 'package:client_attendance/src/common/data/mappers/attendance_failure_mapper.dart';
import 'package:client_attendance/src/common/data/mappers/attendance_mapper.dart';
import 'package:client_attendance/src/common/domain/entities/event_check_in_code.dart';
import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:client_attendance/src/common/domain/entities/scan_result.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: AttendanceRepository)
class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._remote);

  final AttendanceRemoteDataSource _remote;

  @override
  FutureEither<EventCheckInCode> getQrCode(String eventId) => _call(
    'getQrCode',
    () async => (await _remote.getQrCode(eventId)).toEntity(),
  );

  @override
  FutureEither<OrganizerAttendanceSummary> getSummary(String eventId) => _call(
    'getSummary',
    () async => (await _remote.getSummary(eventId)).toEntity(),
  );

  @override
  FutureEither<ScanResult> submitScan(
    String eventId, {
    required String token,
    required bool joinAndCheckIn,
    required String idempotencyKey,
  }) => _call(
    'submitScan',
    () async => (await _remote.submitScan(
      eventId,
      token: token,
      joinAndCheckIn: joinAndCheckIn,
      idempotencyKey: idempotencyKey,
    )).toEntity(),
  );

  @override
  FutureEither<RosterPage> listRoster(
    String eventId, {
    required int page,
    required int limit,
  }) => _call(
    'listRoster',
    () async => (await _remote.listRoster(
      eventId,
      page: page,
      limit: limit,
    )).toEntity(),
  );

  @override
  FutureEither<OrganizerAttendanceSummary> submitCheckOff(
    String eventId, {
    required List<String> markUserIds,
    required List<String> unmarkUserIds,
    required bool confirmQrRemoval,
  }) => _call(
    'submitCheckOff',
    () async => (await _remote.submitCheckOff(
      eventId,
      markUserIds: markUserIds,
      unmarkUserIds: unmarkUserIds,
      confirmQrRemoval: confirmQrRemoval,
    )).toEntity(),
  );

  Future<Either<Failure, T>> _call<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.$operation',
        );
        return Left(failure.toAttendanceFailure());
      }
      // A response that does not match the contract (generated decoders throw
      // errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
