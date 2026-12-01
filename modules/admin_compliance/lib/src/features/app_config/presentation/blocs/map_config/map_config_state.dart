part of 'map_config_bloc.dart';

final class MapConfigState extends Equatable {
  const MapConfigState({
    this.status = const StateStatus.initial(),
    this.view,
  });

  final StateStatus status;

  /// The loaded configuration; it stays while a reload runs or fails.
  final MapConfigView? view;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, view];
}
