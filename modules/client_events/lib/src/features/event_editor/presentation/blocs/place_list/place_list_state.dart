part of 'place_list_bloc.dart';

@freezed
sealed class PlaceListState with _$PlaceListState {
  const factory PlaceListState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<PlaceSummary>[]) List<PlaceSummary> places,
    @Default('') String query,

    /// The event category narrows the list (BRQ-04 S7.1).
    @Default(false) bool filterByCategory,
    String? categoryId,
  }) = _PlaceListState;
}
