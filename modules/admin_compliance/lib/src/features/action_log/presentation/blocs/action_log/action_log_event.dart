part of 'action_log_bloc.dart';

sealed class ActionLogEvent extends Equatable {
  const ActionLogEvent();

  @override
  List<Object?> get props => const [];
}

final class ActionLogStartedEvent extends ActionLogEvent {
  const ActionLogStartedEvent();
}

/// Read the current page again.
final class ActionLogRefreshedEvent extends ActionLogEvent {
  const ActionLogRefreshedEvent();
}

final class ActionLogPageChangedEvent extends ActionLogEvent {
  const ActionLogPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

final class ActionLogFilterChangedEvent extends ActionLogEvent {
  const ActionLogFilterChangedEvent(this.filter);

  final ActionLogFilter filter;

  @override
  List<Object?> get props => [filter];
}
