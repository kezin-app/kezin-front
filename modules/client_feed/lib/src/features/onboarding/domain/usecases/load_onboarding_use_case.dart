import 'dart:async';

import 'package:client_feed/src/features/onboarding/domain/analytics/onboarding_events.dart';
import 'package:client_feed/src/features/onboarding/domain/entities/onboarding_data.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Loads the cities and interests of the guest onboarding in the interface
/// language [String] (`ru`, `kk` or `en`), with the default city (Almaty) and
/// the choices made before (BRQ-01 S1 steps 1–2). Without any city there is
/// nothing to choose: an [InvalidResponseFailure]. A failure is tracked once.
@lazySingleton
class LoadOnboardingUseCase extends UseCase<OnboardingData, String> {
  LoadOnboardingUseCase(this._catalogs, this._store);

  final CatalogRepository _catalogs;
  final GuestChoicesStore _store;

  @override
  FutureEither<OnboardingData> call(String params) async {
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
      final defaultCity = loadedCities.firstWhere(
        (city) => city.isDefault,
        orElse: () => loadedCities.first,
      );
      return Right(
        OnboardingData(
          cities: loadedCities,
          categories: [...categories.getOrElse(() => const [])]
            ..sort((a, b) => a.position.compareTo(b.position)),
          defaultCityId: defaultCity.id,
          saved: await _store.read(),
        ),
      );
    } on Object {
      return _failed(UnknownFailure(source: '$runtimeType'));
    }
  }

  Either<Failure, OnboardingData> _failed(Failure failure) {
    unawaited(Analytics.track(OnboardingUseCaseEvent.failure('load', failure)));
    return Left(failure);
  }
}
