part of 'popular_places_bloc.dart';

@freezed
sealed class PopularPlacesState with _$PopularPlacesState {
  const factory PopularPlacesState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<PopularPlace>[]) List<PopularPlace> places,
  }) = _PopularPlacesState;
}
