part of 'place_form_bloc.dart';

sealed class PlaceFormEvent extends Equatable {
  const PlaceFormEvent();

  @override
  List<Object?> get props => const [];
}

final class PlaceFormStartedEvent extends PlaceFormEvent {
  const PlaceFormStartedEvent({this.placeId});

  /// The place to edit; null opens an empty form.
  final String? placeId;

  @override
  List<Object?> get props => [placeId];
}

final class PlaceFormRetriedEvent extends PlaceFormEvent {
  const PlaceFormRetriedEvent();
}
