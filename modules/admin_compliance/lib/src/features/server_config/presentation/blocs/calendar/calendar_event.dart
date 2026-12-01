part of 'calendar_bloc.dart';

sealed class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object?> get props => const [];
}

final class CalendarStartedEvent extends CalendarEvent {
  const CalendarStartedEvent();
}

/// Read the current page again.
final class CalendarRefreshedEvent extends CalendarEvent {
  const CalendarRefreshedEvent();
}

final class CalendarPageChangedEvent extends CalendarEvent {
  const CalendarPageChangedEvent(this.page);

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [page];
}
