part of 'stop_word_create_bloc.dart';

sealed class StopWordCreateEvent extends Equatable {
  const StopWordCreateEvent();

  @override
  List<Object?> get props => const [];
}

final class StopWordCreateSubmittedEvent extends StopWordCreateEvent {
  const StopWordCreateSubmittedEvent(this.request);

  final StopWordCreateRequest request;

  @override
  List<Object?> get props => [request];
}

/// Forget the last result: the dialog opens clean.
final class StopWordCreateResetEvent extends StopWordCreateEvent {
  const StopWordCreateResetEvent();
}
