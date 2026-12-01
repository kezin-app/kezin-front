part of 'event_bloc.dart';

final class EventState extends Equatable {
  const EventState({
    this.status = const StateStatus.initial(),
    this.event,
    this.loadedAt,
  });

  final StateStatus status;

  /// The card; it stays while a reload runs or fails.
  final StaffEvent? event;
  final DateTime? loadedAt;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  EventState copyWith({
    StateStatus? status,
    StaffEvent? event,
    DateTime? loadedAt,
  }) => EventState(
    status: status ?? this.status,
    event: event ?? this.event,
    loadedAt: loadedAt ?? this.loadedAt,
  );

  @override
  List<Object?> get props => [status, event, loadedAt];
}
