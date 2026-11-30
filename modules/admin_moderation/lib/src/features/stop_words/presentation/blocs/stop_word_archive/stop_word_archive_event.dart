part of 'stop_word_archive_bloc.dart';

sealed class StopWordArchiveEvent extends Equatable {
  const StopWordArchiveEvent();

  @override
  List<Object?> get props => const [];
}

final class StopWordArchiveSubmittedEvent extends StopWordArchiveEvent {
  const StopWordArchiveSubmittedEvent(this.request);

  final StopWordArchiveRequest request;

  @override
  List<Object?> get props => [request];
}

/// Forget the last result: the dialog opens clean.
final class StopWordArchiveResetEvent extends StopWordArchiveEvent {
  const StopWordArchiveResetEvent();
}
