part of 'place_confirm_bloc.dart';

final class PlaceConfirmState extends Equatable {
  const PlaceConfirmState({
    this.status = const StateStatus.initial(),
    this.confirmed,
  });

  final StateStatus status;

  /// The place as the server holds it after the confirmation.
  final PlaceDetails? confirmed;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, confirmed];
}
