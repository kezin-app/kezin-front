part of 'roster_bloc.dart';

@freezed
sealed class RosterEvent with _$RosterEvent {
  const factory RosterEvent.started() = _Started;

  /// The Organizer confirmed the release.
  const factory RosterEvent.releaseRequested() = _ReleaseRequested;
}
