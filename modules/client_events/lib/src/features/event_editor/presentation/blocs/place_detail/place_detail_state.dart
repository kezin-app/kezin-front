part of 'place_detail_bloc.dart';

@freezed
sealed class PlaceDetailState with _$PlaceDetailState {
  const factory PlaceDetailState({
    @Default(StateStatus.initial()) StateStatus status,
    PlaceDetails? place,

    /// A retry after an error runs: the error stays on screen and its Retry
    /// button shows its loading state.
    @Default(false) bool retrying,
  }) = _PlaceDetailState;
}
