part of 'waitlist_bloc.dart';

@freezed
sealed class WaitlistState with _$WaitlistState {
  const factory WaitlistState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<WaitlistEntry>[]) List<WaitlistEntry> entries,
    @Default(StateStatus.initial()) StateStatus promoteStatus,

    /// The name of the person just promoted.
    String? promotedName,
  }) = _WaitlistState;
}
