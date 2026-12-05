import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/analytics/feed_mode_events.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Saves the mode (BRQ-03 S2 step 3): on the server for a signed-in user, on
/// the device for a guest.
@lazySingleton
class SetFeedModeUseCase extends UseCase<Unit, FeedMode> {
  SetFeedModeUseCase(this._modes, this._tokenStorage);

  final FeedModeRepository _modes;
  final TokenStorage _tokenStorage;

  @override
  FutureEither<Unit> call(FeedMode params) async {
    try {
      final signedIn = await _tokenStorage.containsRefreshToken();
      final result =
          (signedIn
                ? await _modes.writeUserMode(params)
                : await _modes.writeGuestMode(params))
            ..fold(
              (failure) => unawaited(
                Analytics.track(FeedModeUseCaseEvent.failure('save', failure)),
              ),
              (_) {},
            );
      return result;
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(Analytics.track(FeedModeUseCaseEvent.failure('save', failure)));
      return Left(failure);
    }
  }
}
