part of 'district_picker_bloc.dart';

@freezed
sealed class DistrictPickerEvent with _$DistrictPickerEvent {
  const factory DistrictPickerEvent.started({
    required String cityId,
    required String languageCode,
  }) = _Started;
}
