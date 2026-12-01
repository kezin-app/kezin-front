part of 'place_location_search_bloc.dart';

final class PlaceLocationSearchState extends Equatable {
  const PlaceLocationSearchState({
    this.status = const StateStatus.initial(),
    this.query = '',
    this.results = const [],
  });

  final StateStatus status;
  final String query;
  final List<PlaceLocation> results;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, query, results];
}
