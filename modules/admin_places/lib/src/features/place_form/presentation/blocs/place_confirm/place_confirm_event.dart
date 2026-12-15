part of 'place_confirm_bloc.dart';

sealed class PlaceConfirmEvent extends Equatable {
  const PlaceConfirmEvent();

  @override
  List<Object?> get props => const [];
}

final class PlaceConfirmSubmittedEvent extends PlaceConfirmEvent {
  const PlaceConfirmSubmittedEvent(this.revision);

  final PlaceRevision revision;

  @override
  List<Object?> get props => [revision];
}

final class PlaceConfirmResetEvent extends PlaceConfirmEvent {
  const PlaceConfirmResetEvent();
}
