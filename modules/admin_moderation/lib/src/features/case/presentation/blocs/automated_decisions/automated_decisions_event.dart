part of 'automated_decisions_bloc.dart';

sealed class AutomatedDecisionsEvent extends Equatable {
  const AutomatedDecisionsEvent();

  @override
  List<Object?> get props => const [];
}

/// Load the automated decisions of the user of the case.
final class AutomatedDecisionsStartedEvent extends AutomatedDecisionsEvent {
  const AutomatedDecisionsStartedEvent(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

/// Read them again (a lift, an appeal decision or a reload of the case).
final class AutomatedDecisionsRefreshedEvent extends AutomatedDecisionsEvent {
  const AutomatedDecisionsRefreshedEvent();
}
