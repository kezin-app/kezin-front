part of 'place_hours_bloc.dart';

@freezed
sealed class PlaceHoursEvent with _$PlaceHoursEvent {
  /// The place or the event time changed.
  const factory PlaceHoursEvent.checked({
    String? placeId,
    DateTime? startAt,
    DateTime? endAt,
  }) = _Checked;
}
