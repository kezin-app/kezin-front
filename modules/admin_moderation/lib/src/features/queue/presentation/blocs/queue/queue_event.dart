part of 'queue_bloc.dart';

sealed class QueueEvent extends Equatable {
  const QueueEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened: load the first page.
final class QueueStartedEvent extends QueueEvent {
  const QueueStartedEvent();
}

/// Reload the current page (the retry and refresh buttons).
final class QueueRefreshedEvent extends QueueEvent {
  const QueueRefreshedEvent();
}

/// Apply new filters; the queue goes back to its first page.
final class QueueFilterChangedEvent extends QueueEvent {
  const QueueFilterChangedEvent(this.filter);

  final QueueFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Go to a page (1-based).
final class QueuePageChangedEvent extends QueueEvent {
  const QueuePageChangedEvent(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}
