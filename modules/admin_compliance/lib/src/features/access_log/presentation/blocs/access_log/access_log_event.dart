part of 'access_log_bloc.dart';

sealed class AccessLogEvent extends Equatable {
  const AccessLogEvent();

  @override
  List<Object?> get props => const [];
}

final class AccessLogStartedEvent extends AccessLogEvent {
  const AccessLogStartedEvent();
}

/// Read the current page again.
final class AccessLogRefreshedEvent extends AccessLogEvent {
  const AccessLogRefreshedEvent();
}

final class AccessLogPageChangedEvent extends AccessLogEvent {
  const AccessLogPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}

final class AccessLogFilterChangedEvent extends AccessLogEvent {
  const AccessLogFilterChangedEvent(this.filter);

  final AccessLogFilter filter;

  @override
  List<Object?> get props => [filter];
}
