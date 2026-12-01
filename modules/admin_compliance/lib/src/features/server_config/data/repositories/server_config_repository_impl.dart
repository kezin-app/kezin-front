import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/features/server_config/data/datasources/server_config_remote_data_source.dart';
import 'package:admin_compliance/src/features/server_config/data/mappers/server_config_mapper.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/repositories/server_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ServerConfigRepository)
class ServerConfigRepositoryImpl implements ServerConfigRepository {
  ServerConfigRepositoryImpl(this._remoteDataSource);

  final ServerConfigRemoteDataSource _remoteDataSource;

  /// Runs [call] and returns what it answers, or the failure it throws.
  FutureEither<T> _run<T>(String operation, Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Object catch (error) {
      return Left(
        error.toAdminApiFailure(source: '$runtimeType.$operation'),
      );
    }
  }

  @override
  FutureEither<ParameterPage> listParameters({
    required int page,
    int limit = ServerConfigRules.pageSize,
  }) => _run(
    'listParameters',
    () async => (await _remoteDataSource.listParameters(
      pageNumber: page,
      limit: limit,
    )).toEntity(),
  );

  @override
  FutureEither<ServerParameter> updateParameter(ParameterEdit edit) =>
      _run('updateParameter', () async {
        final response = await _remoteDataSource.updateParameter(
          edit.key,
          api.AdminAppParameterUpdateRequest(
            boolValue: edit.boolValue,
            intValue: edit.intValue,
            reason: edit.reason,
          ),
        );
        return response.toEntity();
      });

  @override
  FutureEither<CalendarPage> listCalendarDays({
    required int page,
    int limit = ServerConfigRules.pageSize,
  }) => _run(
    'listCalendarDays',
    () async => (await _remoteDataSource.listCalendarDays(
      pageNumber: page,
      limit: limit,
    )).toEntity(),
  );

  @override
  FutureEither<CalendarDay> updateCalendarDay(CalendarDayEdit edit) =>
      _run('updateCalendarDay', () async {
        final response = await _remoteDataSource.updateCalendarDay(
          calendarDateText(edit.day),
          api.AdminAppCalendarDayUpdateRequest(
            isWorkingDay: edit.isWorkingDay,
            note: edit.note,
          ),
        );
        final day = response.toEntity();
        if (day == null) throw const FormatException('Not a date.');
        return day;
      });
}
