part of 'place_state_change_bloc.dart';

final class PlaceStateChangeState extends Equatable {
  const PlaceStateChangeState({this.status = const StateStatus.initial()});

  final StateStatus status;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status];
}
