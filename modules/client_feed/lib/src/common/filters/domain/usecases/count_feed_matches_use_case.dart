import 'dart:async';

import 'package:client_feed/src/common/filters/domain/analytics/feed_filters_events.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_count_repository.dart';
import 'package:client_feed/src/common/session/domain/usecases/read_guest_city_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The number of events that match the draft filters, for "Show N events"
/// (BRQ-03 S3 step 2). The city is the draft's, else the guest's device
/// city; a signed-in user's profile city is applied by the server.
@lazySingleton
class CountFeedMatchesUseCase extends UseCase<int, FeedFilters> {
  CountFeedMatchesUseCase(this._repository, this._guestCity);

  final FeedCountRepository _repository;
  final ReadGuestCityUseCase _guestCity;

  @override
  FutureEither<int> call(FeedFilters params) async {
    final guestCity = await _guestCity(const NoParams());
    final result = await guestCity.fold<FutureEither<int>>(
      (failure) async => Left(failure),
      (guestCity) => _repository.count(
        cityId: params.cityId ?? guestCity,
        query: params.toQuery(almatyNow()),
      ),
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(FeedFiltersUseCaseEvent.failure('count', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
