part of 'filter_panel_bloc.dart';

@freezed
sealed class FilterPanelState with _$FilterPanelState {
  const factory FilterPanelState({
    @Default(FeedFilters.empty) FeedFilters draft,

    /// The number of matches of the draft; null while asked for or when it
    /// could not be loaded (the button then has no number).
    int? count,
  }) = _FilterPanelState;
}
