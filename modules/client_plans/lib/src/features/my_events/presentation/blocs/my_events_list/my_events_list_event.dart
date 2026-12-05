part of 'my_events_list_bloc.dart';

@freezed
sealed class MyEventsListEvent with _$MyEventsListEvent {
  /// The list opened, or "Retry" was tapped, or a pull to refresh.
  const factory MyEventsListEvent.loaded() = MyEventsListLoaded;
}
