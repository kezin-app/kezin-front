part of 'age_reviews_bloc.dart';

final class AgeReviewsState extends Equatable {
  const AgeReviewsState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.page = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.filter,
    this.canDecide = false,
    this.loadedAt,
  });

  final StateStatus status;

  /// The loaded page; it stays while a reload runs or fails.
  final List<AgeReview> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// The status the list is narrowed to; null shows all.
  final AgeReviewStatus? filter;

  /// False for Support, who reads the list only.
  final bool canDecide;
  final DateTime? loadedAt;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  AgeReviewsState copyWith({
    StateStatus? status,
    List<AgeReview>? items,
    int? page,
    int? totalPages,
    int? totalItems,
    AgeReviewStatus? filter,
    bool clearFilter = false,
    bool? canDecide,
    DateTime? loadedAt,
  }) => AgeReviewsState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    filter: clearFilter ? null : (filter ?? this.filter),
    canDecide: canDecide ?? this.canDecide,
    loadedAt: loadedAt ?? this.loadedAt,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    totalPages,
    totalItems,
    filter,
    canDecide,
    loadedAt,
  ];
}
