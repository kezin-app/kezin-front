import 'dart:async';

import 'package:client_feed/src/common/popular_places/domain/analytics/popular_places_events.dart';
import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:client_feed/src/common/popular_places/domain/repositories/popular_places_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The popular places shown while the city has no upcoming events (BRQ-03
/// A12, AC13). A guest sends the city kept on the device; a signed-in user's
/// profile city is applied by the server. A failure is tracked once.
@lazySingleton
class LoadPopularPlacesUseCase extends UseCase<List<PopularPlace>, NoParams> {
  LoadPopularPlacesUseCase(
    this._repository,
    this._tokenStorage,
    this._guestChoices,
  );

  final PopularPlacesRepository _repository;
  final TokenStorage _tokenStorage;
  final GuestChoicesStore _guestChoices;

  @override
  FutureEither<List<PopularPlace>> call(NoParams params) async {
    try {
      final signedIn = await _tokenStorage.containsRefreshToken();
      final cityId = signedIn ? null : (await _guestChoices.read()).cityId;
      final result = await _repository.list(cityId: cityId);
      result.fold(
        (failure) => unawaited(
          Analytics.track(PopularPlacesUseCaseEvent.failure(failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(Analytics.track(PopularPlacesUseCaseEvent.failure(failure)));
      return Left(failure);
    }
  }
}
