part of 'place_detail_bloc.dart';

@freezed
sealed class PlaceDetailState with _$PlaceDetailState {
  const factory PlaceDetailState({
    @Default(StateStatus.initial()) StateStatus status,
    PlaceDetails? place,
  }) = _PlaceDetailState;
}
