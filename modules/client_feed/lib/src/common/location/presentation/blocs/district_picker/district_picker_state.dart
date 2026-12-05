part of 'district_picker_bloc.dart';

@freezed
sealed class DistrictPickerState with _$DistrictPickerState {
  const factory DistrictPickerState({
    @Default(StateStatus.initial()) StateStatus status,

    /// A retry after an error runs: the error stays on screen and its Retry
    /// button shows the loading state.
    @Default(false) bool isRetrying,
    @Default(<NearYouDistrict>[]) List<NearYouDistrict> districts,
  }) = _DistrictPickerState;
}
