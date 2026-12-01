import 'dart:async';

import 'package:client_feed/src/common/filters/domain/analytics/feed_filters_events.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filter_options.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Loads the cities and interests the filter sheet offers, names in the
/// interface language [String] (`ru`, `kk` or `en`), with the city the feed
/// uses (BRQ-03 S3 step 1). Without any city there is nothing to choose: an
/// [InvalidResponseFailure]. A failure is tracked once.
@lazySingleton
class LoadFeedFilterOptionsUseCase extends UseCase<FeedFilterOptions, String> {
  LoadFeedFilterOptionsUseCase(
    this._catalogs,
    this._tokenStorage,
    this._guestChoices,
  );

  final CatalogRepository _catalogs;
  final TokenStorage _tokenStorage;
  final GuestChoicesStore _guestChoices;

  @override
  FutureEither<FeedFilterOptions> call(String params) async {
    try {
      final (cities, categories) = await (
        _catalogs.cities(languageCode: params),
        _catalogs.categories(languageCode: params),
      ).wait;
      final failure =
          cities.fold<Failure?>((failure) => failure, (_) => null) ??
          categories.fold<Failure?>((failure) => failure, (_) => null);
      if (failure != null) return _failed(failure);
      final loadedCities = cities.getOrElse(() => const []);
      if (loadedCities.isEmpty) {
        return _failed(InvalidResponseFailure(source: '$runtimeType'));
      }
      final signedIn = await _tokenStorage.containsRefreshToken();
      final guestCity = signedIn ? null : (await _guestChoices.read()).cityId;
      final defaultCity = loadedCities.firstWhere(
        (city) => city.isDefault,
        orElse: () => loadedCities.first,
      );
      final base = loadedCities.any((city) => city.id == guestCity)
          ? guestCity
          : defaultCity.id;
      return Right(
        FeedFilterOptions(
          cities: loadedCities,
          categories: [...categories.getOrElse(() => const [])]
            ..sort((a, b) => a.position.compareTo(b.position)),
          baseCityId: base,
        ),
      );
    } on Object {
      return _failed(UnknownFailure(source: '$runtimeType'));
    }
  }

  Either<Failure, FeedFilterOptions> _failed(Failure failure) {
    unawaited(
      Analytics.track(FeedFiltersUseCaseEvent.failure('options', failure)),
    );
    return Left(failure);
  }
}
