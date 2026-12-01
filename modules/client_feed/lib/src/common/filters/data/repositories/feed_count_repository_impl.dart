import 'package:client_feed/src/common/filters/data/datasources/feed_count_remote_data_source.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_count_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: FeedCountRepository)
class FeedCountRepositoryImpl implements FeedCountRepository {
  FeedCountRepositoryImpl(this._remoteDataSource);

  final FeedCountRemoteDataSource _remoteDataSource;

  @override
  FutureEither<int> count({required FeedQuery query, String? cityId}) async {
    try {
      return Right(
        await _remoteDataSource.count(
          cityId: cityId,
          categoryIds: query.categoryIds.isEmpty ? null : query.categoryIds,
          dateFrom: query.dateFrom,
          dateTo: query.dateTo,
          languages: query.languages.isEmpty ? null : query.languages,
          hasFreeSeats: query.hasFreeSeats ? true : null,
        ),
      );
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.count'));
      }
      // A response that does not match the contract.
      return Left(InvalidResponseFailure(source: '$runtimeType.count'));
    }
  }
}
