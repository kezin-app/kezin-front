import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_filters_repository.dart';
import 'package:client_feed/src/common/location/domain/entities/near_you_selection.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:client_feed/src/features/feed/domain/analytics/load_feed_events.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/repositories/feed_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class LoadFeedParams extends Equatable {
  const LoadFeedParams({this.page = 1, this.near = const NearYouNothing()});

  /// 1-based page; the first page is also what pull to refresh asks for.
  final int page;

  /// What "near you" is based on right now (BRQ-03 S6).
  final NearYouSelection near;

  @override
  List<Object?> get props => [page, near];
}

/// Loads a page of the feed (BRQ-03 S1, A3, A7, R7). A guest sends the
/// city, interests and feed mode kept on the device (no interests when the
/// feed is non-personalized, BRQ-03 S2); a signed-in user sends none of them
/// (the server reads the profile). The filters of the device (BRQ-03 S3) and
/// the "near you" selection (S6) go with every page. When the first page
/// fails for lack of a network the last cached first page is returned,
/// marked as cached. A failure is tracked once, without any value of the feed.
@lazySingleton
class LoadFeedUseCase extends UseCase<FeedPage, LoadFeedParams> {
  LoadFeedUseCase(
    this._repository,
    this._session,
    this._guestChoices,
    this._modes,
    this._filters,
  );

  final FeedRepository _repository;
  final SessionStatusRepository _session;
  final GuestChoicesStore _guestChoices;
  final FeedModeRepository _modes;
  final FeedFiltersRepository _filters;

  @override
  FutureEither<FeedPage> call(LoadFeedParams params) async {
    final session = await _session.isSignedIn();
    final sessionFailure = session.fold<Failure?>((f) => f, (_) => null);
    if (sessionFailure != null) return _failed(sessionFailure);
    final signedIn = session.getOrElse(() => false);
    GuestChoices? choices;
    FeedMode? mode;
    if (!signedIn) {
      final read = await _guestChoices.read();
      final readFailure = read.fold<Failure?>((f) => f, (_) => null);
      if (readFailure != null) return _failed(readFailure);
      choices = read.getOrElse(() => const GuestChoices());
      // An unreadable guest mode reads as the default.
      mode = (await _modes.readGuestMode()).getOrElse(
        () => FeedMode.personalized,
      );
    }
    // Unreadable filters read as none; the feed still opens.
    final filters = (await _filters.read()).getOrElse(() => FeedFilters.empty);
    final query = filters.toQuery(almatyNow());
    // A city chosen in the filters wins over the guest's device city.
    final cityId = filters.cityId ?? choices?.cityId;
    // Interests are not used by the non-personalized feed (BRQ-03 4.7).
    final interestIds = mode == FeedMode.nonPersonalized
        ? const <String>[]
        : choices?.interestIds ?? const <String>[];
    final result = await _repository.loadFeed(
      page: params.page,
      cityId: cityId,
      mode: mode,
      rankingInterestIds: interestIds,
      query: query,
      near: params.near,
    );
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure == null) return result;
    // A cached page holds no filter but the city: with other filters on it
    // would be wrong, so offline shows the error state (BRQ-03 A3).
    if (failure is NoConnectionFailure &&
        params.page == 1 &&
        query == const FeedQuery() &&
        params.near is NearYouNothing) {
      // An unreadable cache reads as empty.
      final cached = (await _repository.readCachedFeed(
        cityId: cityId,
        mode: mode,
      )).getOrElse(() => null);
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
    return _failed(failure);
  }

  Either<Failure, FeedPage> _failed(Failure failure) {
    unawaited(Analytics.track(LoadFeedUseCaseEvent.failure(failure)));
    return Left(failure);
  }
}
