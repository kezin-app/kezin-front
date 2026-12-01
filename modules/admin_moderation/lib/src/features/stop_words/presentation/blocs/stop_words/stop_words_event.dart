part of 'stop_words_bloc.dart';

sealed class StopWordsEvent extends Equatable {
  const StopWordsEvent();

  @override
  List<Object?> get props => const [];
}

final class StopWordsStartedEvent extends StopWordsEvent {
  const StopWordsStartedEvent();
}

/// Read the current page again (after a change or a failure).
final class StopWordsRefreshedEvent extends StopWordsEvent {
  const StopWordsRefreshedEvent();
}

final class StopWordsPageChangedEvent extends StopWordsEvent {
  const StopWordsPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

/// Narrow the list; a null value shows all of that kind.
final class StopWordsFilterChangedEvent extends StopWordsEvent {
  const StopWordsFilterChangedEvent({this.language, this.severity});

  final StopWordLanguage? language;
  final StopWordSeverity? severity;

  @override
  List<Object?> get props => [language, severity];
}

/// Sort by a column; the sorted column again reverses its order.
final class StopWordsSortChangedEvent extends StopWordsEvent {
  const StopWordsSortChangedEvent(this.key);

  final StopWordSortKey key;

  @override
  List<Object?> get props => [key];
}
