part of 'age_reviews_bloc.dart';

sealed class AgeReviewsEvent extends Equatable {
  const AgeReviewsEvent();

  @override
  List<Object?> get props => const [];
}

final class AgeReviewsStartedEvent extends AgeReviewsEvent {
  const AgeReviewsStartedEvent();
}

/// Read the current page again (after a decision or a failure).
final class AgeReviewsRefreshedEvent extends AgeReviewsEvent {
  const AgeReviewsRefreshedEvent();
}

final class AgeReviewsPageChangedEvent extends AgeReviewsEvent {
  const AgeReviewsPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

/// Narrow the list to one status; null shows all.
final class AgeReviewsFilterChangedEvent extends AgeReviewsEvent {
  const AgeReviewsFilterChangedEvent(this.status);

  final AgeReviewStatus? status;

  @override
  List<Object?> get props => [status];
}
