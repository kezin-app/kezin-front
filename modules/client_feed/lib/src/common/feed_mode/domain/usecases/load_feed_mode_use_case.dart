import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/analytics/feed_mode_events.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The mode the switch shows (BRQ-03 S2 step 3): the server's value for a
/// signed-in user, the device's value for a guest.
@lazySingleton
class LoadFeedModeUseCase extends UseCase<FeedMode, NoParams> {
  LoadFeedModeUseCase(this._repository, this._tokenStorage);

  final FeedModeRepository _repository;
  final TokenStorage _tokenStorage;

  @override
  FutureEither<FeedMode> call(NoParams params) async {
    try {
      final signedIn = await _tokenStorage.containsRefreshToken();
      if (!signedIn) return Right(await _repository.readGuestMode());
      final result = await _repository.readUserMode();
      result.fold(
        (failure) => unawaited(
          Analytics.track(FeedModeUseCaseEvent.failure('load', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(Analytics.track(FeedModeUseCaseEvent.failure('load', failure)));
      return Left(failure);
    }
  }
}
