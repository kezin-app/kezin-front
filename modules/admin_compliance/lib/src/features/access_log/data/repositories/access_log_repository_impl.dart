import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/access_log/data/datasources/access_log_remote_data_source.dart';
import 'package:admin_compliance/src/features/access_log/data/mappers/access_log_mapper.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_filter.dart';
import 'package:admin_compliance/src/features/access_log/domain/repositories/access_log_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AccessLogRepository)
class AccessLogRepositoryImpl implements AccessLogRepository {
  AccessLogRepositoryImpl(this._remoteDataSource);

  final AccessLogRemoteDataSource _remoteDataSource;

  static String? _text(String value) => value.isEmpty ? null : value;

  @override
  FutureEither<LogPage<AccessLogEntry>> list({
    required AccessLogFilter filter,
    required int page,
    int limit = LogRules.pageSize,
  }) async {
    final source = '$runtimeType.list';
    try {
      final kind = filter.kind;
      final response = await _remoteDataSource.list(
        pageNumber: page,
        limit: limit,
        actorId: _text(filter.actorId),
        objectType: _text(filter.objectType),
        objectId: _text(filter.objectId),
        accessKind: kind == null || kind == AccessKind.unknown
            ? null
            : AdminAuditAccessKind.fromJson(kind.value),
        from: filter.from?.toUtc().toIso8601String(),
        to: filter.to?.toUtc().toIso8601String(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
