import 'package:admin_api/admin_api.dart';
import 'package:admin_events/src/features/events/data/datasources/attendance_remote_data_source.dart';
import 'package:admin_events/src/features/events/data/mappers/attendance_mapper.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:admin_events/src/features/events/domain/repositories/attendance_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AttendanceRepository)
class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._remoteDataSource);

  final AttendanceRemoteDataSource _remoteDataSource;

  @override
  FutureEither<EventAttendance> get(String eventId) async {
    final source = '$runtimeType.get';
    try {
      return Right((await _remoteDataSource.get(eventId)).toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
