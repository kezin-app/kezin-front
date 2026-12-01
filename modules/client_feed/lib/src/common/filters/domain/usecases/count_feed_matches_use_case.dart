import 'dart:async';

import 'package:client_feed/src/common/filters/domain/analytics/feed_filters_events.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_count_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The number of events that match the draft filters, for "Show N events"
/// (BRQ-03 S3 step 2). The city is the draft's, else the guest's device
/// city; a signed-in user's profile city is applied by the server.
@lazySingleton
class CountFeedMatchesUseCase extends UseCase<int, FeedFilters> {
  CountFeedMatchesUseCase(
    this._repository,
    this._tokenStorage,
    this._guestChoices,
  );

  final FeedCountRepository _repository;
  final TokenStorage _tokenStorage;
  final GuestChoicesStore _guestChoices;

  @override
  FutureEither<int> call(FeedFilters params) async {
    try {
      final signedIn = await _tokenStorage.containsRefreshToken();
      final guestCity = signedIn ? null : (await _guestChoices.read()).cityId;
      final result = await _repository.count(
        cityId: params.cityId ?? guestCity,
        query: params.toQuery(almatyNow()),
      );
      result.fold(
        (failure) => unawaited(
          Analytics.track(FeedFiltersUseCaseEvent.failure('count', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(
        Analytics.track(FeedFiltersUseCaseEvent.failure('count', failure)),
      );
      return Left(failure);
    }
  }
}
