part of 'waitlist_bloc.dart';

@freezed
sealed class WaitlistState with _$WaitlistState {
  const factory WaitlistState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<WaitlistEntry>[]) List<WaitlistEntry> entries,
    @Default(StateStatus.initial()) StateStatus promoteStatus,

    /// The entry whose promotion is on its way (its More shows the loading
    /// state).
    String? promotingEntryId,

    /// The name of the person just promoted.
    String? promotedName,
  }) = _WaitlistState;
}
