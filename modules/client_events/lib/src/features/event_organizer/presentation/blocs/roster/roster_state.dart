part of 'roster_bloc.dart';

@freezed
sealed class RosterState with _$RosterState {
  const factory RosterState({
    @Default(StateStatus.initial()) StateStatus status,
    @Default(<RosterEntry>[]) List<RosterEntry> entries,
    @Default(StateStatus.initial()) StateStatus releaseStatus,
    ReleaseResult? released,
  }) = _RosterState;

  const RosterState._();

  int get confirmedCount => entries.where((entry) => entry.confirmed).length;
  int get unconfirmedCount => entries.length - confirmedCount;
}
