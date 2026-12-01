part of 'place_state_change_bloc.dart';

sealed class PlaceStateChangeEvent extends Equatable {
  const PlaceStateChangeEvent();

  @override
  List<Object?> get props => const [];
}

final class PlaceStateChangeSubmittedEvent extends PlaceStateChangeEvent {
  const PlaceStateChangeSubmittedEvent(this.change);

  final PlaceStateChange change;

  @override
  List<Object?> get props => [change];
}

/// Forget the last result: the dialog opens clean.
final class PlaceStateChangeResetEvent extends PlaceStateChangeEvent {
  const PlaceStateChangeResetEvent();
}
