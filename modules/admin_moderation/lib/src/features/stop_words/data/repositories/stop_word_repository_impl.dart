import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/stop_words/data/datasources/stop_word_remote_data_source.dart';
import 'package:admin_moderation/src/features/stop_words/data/mappers/stop_word_mapper.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/repositories/stop_word_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: StopWordRepository)
class StopWordRepositoryImpl implements StopWordRepository {
  StopWordRepositoryImpl(this._remoteDataSource);

  final StopWordRemoteDataSource _remoteDataSource;

  @override
  FutureEither<StopWordPage> list({
    required int page,
    required StopWordSortKey sortKey,
    required bool ascending,
    StopWordLanguage? language,
    StopWordSeverity? severity,
  }) async {
    final source = '$runtimeType.list';
    try {
      final response = await _remoteDataSource.list(
        pageNumber: page,
        limit: StopWordRules.pageSize,
        sortingMethod: ascending
            ? api.AdminUsersListAccountDeletionsSortingMethod.asc
            : api.AdminUsersListAccountDeletionsSortingMethod.desc,
        sortKey: sortKey.wire,
        language: language?.toApi(),
        severity: severity?.toApi(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<StopWord> create(StopWordCreateRequest request) async {
    final source = '$runtimeType.create';
    try {
      final response = await _remoteDataSource.create(
        api.AdminReportStopWordCreateRequest(
          term: request.term,
          language: request.language.toApi(),
          severity: request.severity.toApi(),
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<StopWord> update(StopWordUpdateRequest request) async {
    final source = '$runtimeType.update';
    try {
      final response = await _remoteDataSource.update(
        stopWordId: request.stopWordId,
        body: api.AdminReportStopWordUpdateRequest(
          term: request.term,
          severity: request.severity?.toApi(),
          reason: request.reason,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<StopWord> archive(StopWordArchiveRequest request) async {
    final source = '$runtimeType.archive';
    try {
      final response = await _remoteDataSource.archive(
        stopWordId: request.stopWordId,
        body: api.AdminReportReasonRequest(reason: request.reason),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
