part of 'place_confirm_bloc.dart';

sealed class PlaceConfirmEvent extends Equatable {
  const PlaceConfirmEvent();

  @override
  List<Object?> get props => const [];
}

final class PlaceConfirmSubmittedEvent extends PlaceConfirmEvent {
  const PlaceConfirmSubmittedEvent(this.placeId);

  final String placeId;

  @override
  List<Object?> get props => [placeId];
}

final class PlaceConfirmResetEvent extends PlaceConfirmEvent {
  const PlaceConfirmResetEvent();
}
