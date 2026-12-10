part of 'places_bloc.dart';

final class PlacesState extends Equatable {
  const PlacesState({
    this.status = const StateStatus.initial(),
    this.items = const [],
    this.query = const PlaceListQuery(),
    this.totalPages = 1,
    this.totalItems = 0,
    this.canManage = false,
    this.refreshing = false,
  });

  final StateStatus status;

  /// The loaded page; it stays while a reload runs or fails.
  final List<Place> items;
  final PlaceListQuery query;
  final int totalPages;
  final int totalItems;

  /// False for Support, who reads the catalog only.
  final bool canManage;

  /// Whether the reload that runs was asked for with the Refresh button.
  final bool refreshing;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  PlacesState copyWith({
    StateStatus? status,
    List<Place>? items,
    PlaceListQuery? query,
    int? totalPages,
    int? totalItems,
    bool? canManage,
    bool? refreshing,
  }) => PlacesState(
    status: status ?? this.status,
    items: items ?? this.items,
    query: query ?? this.query,
    totalPages: totalPages ?? this.totalPages,
    totalItems: totalItems ?? this.totalItems,
    canManage: canManage ?? this.canManage,
    refreshing: refreshing ?? this.refreshing,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    query,
    totalPages,
    totalItems,
    canManage,
    refreshing,
  ];
}
