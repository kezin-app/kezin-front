part of 'place_detail_bloc.dart';

@freezed
sealed class PlaceDetailEvent with _$PlaceDetailEvent {
  const factory PlaceDetailEvent.started() = _Started;
}
