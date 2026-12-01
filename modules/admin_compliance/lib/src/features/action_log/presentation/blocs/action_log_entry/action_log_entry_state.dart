part of 'action_log_entry_bloc.dart';

final class ActionLogEntryState extends Equatable {
  const ActionLogEntryState({
    this.status = const StateStatus.initial(),
    this.entry,
  });

  final StateStatus status;
  final ActionLogEntry? entry;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, entry];
}
