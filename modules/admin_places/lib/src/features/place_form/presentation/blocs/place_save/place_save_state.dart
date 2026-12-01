part of 'place_save_bloc.dart';

final class PlaceSaveState extends Equatable {
  const PlaceSaveState({
    this.status = const StateStatus.initial(),
    this.saved,
    this.issues = const [],
  });

  final StateStatus status;

  /// The place as the server saved it.
  final PlaceDetails? saved;

  /// The fields the form was refused for before any request.
  final List<PlaceFormIssue> issues;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, saved, issues];
}
