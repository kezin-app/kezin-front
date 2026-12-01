import 'dart:async';

import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/domain/repositories/feed_filters_repository.dart';
import 'package:client_feed/src/features/feed/domain/analytics/search_events.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/repositories/feed_repository.dart';
import 'package:client_feed/src/features/feed/domain/repositories/recent_searches_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class SearchEventsParams extends Equatable {
  const SearchEventsParams({
    required this.text,
    this.page = 1,
    this.remember = false,
  });

  /// What the person typed; searched when at least `minLength` characters.
  final String text;

  /// 1-based page.
  final int page;

  /// The query was submitted: keep it in the recent searches once it has
  /// results (BRQ-03 S4 step 1).
  final bool remember;

  @override
  List<Object?> get props => [text, page, remember];
}

/// Searches the title and description of Public Events in the city
/// (BRQ-03 S4 steps 2–3, AC6). The active filters of the device apply, and a
/// guest sends the city kept on the device (a filter city wins). A query of
/// fewer than [minLength] characters is not sent. A submitted query that
/// found something is kept in the recent searches. A failure is tracked
/// once, without the query.
@lazySingleton
class SearchEventsUseCase extends UseCase<FeedPage, SearchEventsParams> {
  SearchEventsUseCase(
    this._repository,
    this._tokenStorage,
    this._guestChoices,
    this._filters,
    this._recents,
  );

  /// The shortest query that is searched (BRQ-03 S4 step 2).
  static const minLength = 2;

  final FeedRepository _repository;
  final TokenStorage _tokenStorage;
  final GuestChoicesStore _guestChoices;
  final FeedFiltersRepository _filters;
  final RecentSearchesRepository _recents;

  @override
  FutureEither<FeedPage> call(SearchEventsParams params) async {
    try {
      final text = params.text.trim();
      if (text.length < minLength) {
        return const Right(FeedPage(events: [], page: 1, hasNext: false));
      }
      final signedIn = await _tokenStorage.containsRefreshToken();
      final guestCity = signedIn ? null : (await _guestChoices.read()).cityId;
      final filters = await _filters.read();
      final result = await _repository.searchEvents(
        text: text,
        page: params.page,
        cityId: filters.cityId ?? guestCity,
        query: filters.toQuery(almatyNow()),
      );
      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      if (failure != null) {
        unawaited(Analytics.track(SearchUseCaseEvent.failure(failure)));
        return result;
      }
      final found = result.getOrElse(
        () => const FeedPage(events: [], page: 1, hasNext: false),
      );
      if (params.remember && params.page == 1 && found.events.isNotEmpty) {
        await _recents.add(text);
      }
      return result;
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(Analytics.track(SearchUseCaseEvent.failure(failure)));
      return Left(failure);
    }
  }
}
