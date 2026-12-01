part of 'district_picker_bloc.dart';

@freezed
sealed class DistrictPickerState with _$DistrictPickerState {
  const factory DistrictPickerState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<NearYouDistrict>[]) List<NearYouDistrict> districts,
  }) = _DistrictPickerState;
}
