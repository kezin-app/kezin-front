import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_filters_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The filters kept on the device (BRQ-03 S3, R7); empty when there are none.
@lazySingleton
class LoadFeedFiltersUseCase extends UseCase<FeedFilters, NoParams> {
  LoadFeedFiltersUseCase(this._repository);

  final FeedFiltersRepository _repository;

  @override
  FutureEither<FeedFilters> call(NoParams params) async {
    try {
      return Right(await _repository.read());
    } on Object {
      // Unreadable filters read as none; the feed still opens.
      return const Right(FeedFilters.empty);
    }
  }
}
