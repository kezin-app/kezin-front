part of 'action_log_entry_bloc.dart';

sealed class ActionLogEntryEvent extends Equatable {
  const ActionLogEntryEvent();

  @override
  List<Object?> get props => const [];
}

/// Read one entry with its details and chain hash.
final class ActionLogEntryOpenedEvent extends ActionLogEntryEvent {
  const ActionLogEntryOpenedEvent(this.entryId);

  final String entryId;

  @override
  List<Object?> get props => [entryId];
}
