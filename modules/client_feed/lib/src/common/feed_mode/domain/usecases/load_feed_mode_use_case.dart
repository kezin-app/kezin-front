import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/analytics/feed_mode_events.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The mode the switch shows (BRQ-03 S2 step 3): the server's value for a
/// signed-in user, the device's value for a guest.
@lazySingleton
class LoadFeedModeUseCase extends UseCase<FeedMode, NoParams> {
  LoadFeedModeUseCase(this._repository, this._session);

  final FeedModeRepository _repository;
  final SessionStatusRepository _session;

  @override
  FutureEither<FeedMode> call(NoParams params) async {
    final signedIn = await _session.isSignedIn();
    final result = await signedIn.fold<FutureEither<FeedMode>>(
      (failure) async => Left(failure),
      (signedIn) async => signedIn
          ? _repository.readUserMode()
          // An unreadable guest mode reads as the default.
          : Right(
              (await _repository.readGuestMode()).getOrElse(
                () => FeedMode.personalized,
              ),
            ),
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(FeedModeUseCaseEvent.failure('load', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
