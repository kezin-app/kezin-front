part of 'filter_panel_bloc.dart';

@freezed
sealed class FilterPanelEvent with _$FilterPanelEvent {
  /// The sheet opened with the applied filters as its draft.
  const factory FilterPanelEvent.started(FeedFilters initial) = _Started;

  /// The draft changed (also Reset: the empty filters).
  const factory FilterPanelEvent.changed(FeedFilters draft) = _Changed;

  /// Ask for the number of matches of the draft after [delay].
  const factory FilterPanelEvent.countRequested({required Duration delay}) =
      _CountRequested;
}
