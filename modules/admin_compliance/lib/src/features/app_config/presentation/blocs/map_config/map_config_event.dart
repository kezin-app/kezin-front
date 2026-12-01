part of 'map_config_bloc.dart';

sealed class MapConfigEvent extends Equatable {
  const MapConfigEvent();

  @override
  List<Object?> get props => const [];
}

final class MapConfigStartedEvent extends MapConfigEvent {
  const MapConfigStartedEvent();
}

/// Read the configuration again (after it was saved or a failure).
final class MapConfigRefreshedEvent extends MapConfigEvent {
  const MapConfigRefreshedEvent();
}
