part of 'appealed_action_bloc.dart';

sealed class AppealedActionEvent extends Equatable {
  const AppealedActionEvent();

  @override
  List<Object?> get props => const [];
}

/// Read the action [actionId]; also the retry.
final class AppealedActionRequestedEvent extends AppealedActionEvent {
  const AppealedActionRequestedEvent(this.actionId);

  final String actionId;

  @override
  List<Object?> get props => [actionId];
}
