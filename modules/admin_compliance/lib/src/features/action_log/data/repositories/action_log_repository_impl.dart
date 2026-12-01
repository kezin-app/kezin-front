import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/action_log/data/datasources/action_log_remote_data_source.dart';
import 'package:admin_compliance/src/features/action_log/data/mappers/action_log_mapper.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:admin_compliance/src/features/action_log/domain/repositories/action_log_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ActionLogRepository)
class ActionLogRepositoryImpl implements ActionLogRepository {
  ActionLogRepositoryImpl(this._remoteDataSource);

  final ActionLogRemoteDataSource _remoteDataSource;

  static String? _text(String value) => value.isEmpty ? null : value;

  @override
  FutureEither<LogPage<ActionLogEntry>> list({
    required ActionLogFilter filter,
    required int page,
    int limit = LogRules.pageSize,
  }) async {
    final source = '$runtimeType.list';
    try {
      final response = await _remoteDataSource.list(
        pageNumber: page,
        limit: limit,
        actorId: _text(filter.actorId),
        action: _text(filter.action),
        module: _text(filter.module),
        objectType: _text(filter.objectType),
        objectId: _text(filter.objectId),
        caseId: _text(filter.caseId),
        isEmergency: filter.emergencyOnly ? true : null,
        from: filter.from?.toUtc().toIso8601String(),
        to: filter.to?.toUtc().toIso8601String(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<ActionLogEntry> get(String entryId) async {
    final source = '$runtimeType.get';
    try {
      return Right((await _remoteDataSource.get(entryId)).toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
