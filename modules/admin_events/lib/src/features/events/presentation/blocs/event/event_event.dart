part of 'event_bloc.dart';

sealed class EventEvent extends Equatable {
  const EventEvent();

  @override
  List<Object?> get props => const [];
}

final class EventStartedEvent extends EventEvent {
  const EventStartedEvent(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}

final class EventRefreshedEvent extends EventEvent {
  const EventRefreshedEvent();
}
