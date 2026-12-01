part of 'filter_options_bloc.dart';

@freezed
sealed class FilterOptionsState with _$FilterOptionsState {
  const factory FilterOptionsState({
    @Default(StateStatus.initial()) StateStatus status,
    FeedFilterOptions? options,
  }) = _FilterOptionsState;
}
