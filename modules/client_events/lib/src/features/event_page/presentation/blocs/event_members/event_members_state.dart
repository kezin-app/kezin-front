part of 'event_members_bloc.dart';

@freezed
sealed class EventMembersState with _$EventMembersState {
  const factory EventMembersState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<EventMember>[]) List<EventMember> members,
    @Default(false) bool hasNext,
    @Default(0) int page,
  }) = _EventMembersState;
}
