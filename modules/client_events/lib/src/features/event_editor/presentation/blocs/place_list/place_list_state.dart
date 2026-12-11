part of 'place_list_bloc.dart';

@freezed
sealed class PlaceListState with _$PlaceListState {
  const factory PlaceListState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<PlaceSummary>[]) List<PlaceSummary> places,
    @Default('') String query,

    /// The [places] answer a name search, so they are shown as one list.
    @Default(false) bool isSearchResult,

    /// The categories to filter by; empty until they load or when they fail.
    @Default(<CatalogCategory>[]) List<CatalogCategory> categories,

    /// The category that narrows the list (BRQ-04 S7.1); null is "All".
    String? categoryId,
  }) = _PlaceListState;
}
