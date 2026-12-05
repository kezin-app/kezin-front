part of 'filter_options_bloc.dart';

@freezed
sealed class FilterOptionsState with _$FilterOptionsState {
  const factory FilterOptionsState({
    @Default(StateStatus.initial()) StateStatus status,

    /// A retry after an error runs: the error stays on screen and its Retry
    /// button shows the loading state.
    @Default(false) bool isRetrying,
    FeedFilterOptions? options,
  }) = _FilterOptionsState;
}
