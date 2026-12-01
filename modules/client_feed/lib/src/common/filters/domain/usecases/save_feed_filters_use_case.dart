import 'dart:async';

import 'package:client_feed/src/common/filters/domain/analytics/feed_filters_events.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_filters_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Applies the filters: keeps them on the device (BRQ-03 R7) so the feed,
/// the search and a restart use them. A device that cannot store them is a
/// failure; the caller keeps the previous filters.
@lazySingleton
class SaveFeedFiltersUseCase extends UseCase<FeedFilters, FeedFilters> {
  SaveFeedFiltersUseCase(this._repository);

  final FeedFiltersRepository _repository;

  @override
  FutureEither<FeedFilters> call(FeedFilters params) async {
    try {
      await _repository.write(params);
      return Right(params);
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(
        Analytics.track(FeedFiltersUseCaseEvent.failure('save', failure)),
      );
      return Left(failure);
    }
  }
}
