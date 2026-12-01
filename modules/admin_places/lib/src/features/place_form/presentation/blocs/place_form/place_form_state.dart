part of 'place_form_bloc.dart';

final class PlaceFormState extends Equatable {
  const PlaceFormState({
    this.status = const StateStatus.initial(),
    this.placeId,
    this.data,
  });

  final StateStatus status;
  final String? placeId;
  final PlaceFormData? data;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, placeId, data];
}
