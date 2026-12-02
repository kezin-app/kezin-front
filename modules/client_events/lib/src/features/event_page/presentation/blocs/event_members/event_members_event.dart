part of 'event_members_bloc.dart';

@freezed
sealed class EventMembersEvent with _$EventMembersEvent {
  /// The members section opened (or "Try again" was tapped).
  const factory EventMembersEvent.started() = EventMembersStarted;

  /// "Show more" was tapped.
  const factory EventMembersEvent.moreRequested() = EventMembersMoreRequested;
}
