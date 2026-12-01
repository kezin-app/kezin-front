part of 'stop_word_update_bloc.dart';

sealed class StopWordUpdateEvent extends Equatable {
  const StopWordUpdateEvent();

  @override
  List<Object?> get props => const [];
}

final class StopWordUpdateSubmittedEvent extends StopWordUpdateEvent {
  const StopWordUpdateSubmittedEvent(this.request);

  final StopWordUpdateRequest request;

  @override
  List<Object?> get props => [request];
}

/// Forget the last result: the dialog opens clean.
final class StopWordUpdateResetEvent extends StopWordUpdateEvent {
  const StopWordUpdateResetEvent();
}
