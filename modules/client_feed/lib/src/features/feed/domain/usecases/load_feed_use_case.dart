import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:client_feed/src/features/feed/domain/analytics/load_feed_events.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/repositories/feed_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class LoadFeedParams extends Equatable {
  const LoadFeedParams({this.page = 1});

  /// 1-based page; the first page is also what pull to refresh asks for.
  final int page;

  @override
  List<Object?> get props => [page];
}

/// Loads a page of the feed (BRQ-03 S1, A3, A7, R7). A guest sends the
/// city, interests and feed mode kept on the device (no interests when the
/// feed is non-personalized, BRQ-03 S2); a signed-in user sends none of them
/// (the server reads the profile). When the first page fails for lack of a
/// network the last cached first page is returned, marked as cached. A
/// failure is tracked once, without any value of the feed.
@lazySingleton
class LoadFeedUseCase extends UseCase<FeedPage, LoadFeedParams> {
  LoadFeedUseCase(
    this._repository,
    this._tokenStorage,
    this._guestChoices,
    this._modes,
  );

  final FeedRepository _repository;
  final TokenStorage _tokenStorage;
  final GuestChoicesStore _guestChoices;
  final FeedModeRepository _modes;

  @override
  FutureEither<FeedPage> call(LoadFeedParams params) async {
    try {
      final signedIn = await _tokenStorage.containsRefreshToken();
      final choices = signedIn ? null : await _guestChoices.read();
      final cityId = choices?.cityId;
      final mode = signedIn ? null : await _modes.readGuestMode();
      // Interests are not used by the non-personalized feed (BRQ-03 4.7).
      final interestIds = mode == FeedMode.nonPersonalized
          ? const <String>[]
          : choices?.interestIds ?? const <String>[];
      final result = await _repository.loadFeed(
        page: params.page,
        cityId: cityId,
        mode: mode,
        rankingInterestIds: interestIds,
      );
      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      if (failure == null) return result;
      if (failure is NoConnectionFailure && params.page == 1) {
        final cached = await _repository.readCachedFeed(
          cityId: cityId,
          mode: mode,
        );
        if (cached != null) {
          return Right(
            FeedPage(
              events: cached.events,
              page: cached.page,
              hasNext: cached.hasNext,
              fromCache: true,
            ),
          );
        }
      }
      unawaited(Analytics.track(LoadFeedUseCaseEvent.failure(failure)));
      return result;
    } on Object {
      // A collaborator must not throw; if one does, the screen shows an error.
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(Analytics.track(LoadFeedUseCaseEvent.failure(failure)));
      return Left(failure);
    }
  }
}
