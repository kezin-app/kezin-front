part of 'check_off_bloc.dart';

@freezed
sealed class CheckOffEvent with _$CheckOffEvent {
  /// The screen opened.
  const factory CheckOffEvent.started() = CheckOffStarted;

  /// Retry after a failed load.
  const factory CheckOffEvent.retried() = CheckOffRetried;

  /// A row was ticked or unticked (the screen confirmed the removal of a
  /// record made by a scan first, BRQ-06 S3 step 1).
  const factory CheckOffEvent.toggled(String userId, {required bool ticked}) =
      CheckOffToggled;

  /// «Готово»: save the changes.
  const factory CheckOffEvent.done() = CheckOffDone;
}
