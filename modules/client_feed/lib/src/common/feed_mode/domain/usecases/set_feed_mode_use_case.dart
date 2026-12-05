import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/analytics/feed_mode_events.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Saves the mode (BRQ-03 S2 step 3): on the server for a signed-in user, on
/// the device for a guest.
@lazySingleton
class SetFeedModeUseCase extends UseCase<Unit, FeedMode> {
  SetFeedModeUseCase(this._modes, this._session);

  final FeedModeRepository _modes;
  final SessionStatusRepository _session;

  @override
  FutureEither<Unit> call(FeedMode params) async {
    final signedIn = await _session.isSignedIn();
    final result = await signedIn.fold<FutureEither<Unit>>(
      (failure) async => Left(failure),
      (signedIn) => signedIn
          ? _modes.writeUserMode(params)
          : _modes.writeGuestMode(params),
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(FeedModeUseCaseEvent.failure('save', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
