import 'package:equatable/equatable.dart';

/// What a scan did (contract `AttendanceScanResult`, BRQ-06 S1, A2, A3, A5;
/// BRQ-05 A13), read from a plain string so an unknown value never fails the
/// scanner.
enum ScanOutcome {
  /// A record with method qr was created (AC1).
  checkedIn,

  /// A record with method qr already existed (A3); nothing is duplicated.
  alreadyRecorded,

  /// The user is not a participant but may join and check in from the
  /// scanner (BRQ-05 A13); nothing is created yet.
  joinAvailable,

  /// The participation, the Attendance Confirmation and the record were
  /// created together (BRQ-05 AC16).
  joinedAndCheckedIn,

  /// The device is offline: the scan is queued and sent with retry (A5, AC4).
  queued,

  /// The user backed out of the checks before the first join (BRQ-01 A21):
  /// nothing was sent. Never sent by the server.
  joinDeclined;

  static ScanOutcome fromKey(String key) => switch (key) {
    'already_recorded' => alreadyRecorded,
    'join_available' => joinAvailable,
    'joined_and_checked_in' => joinedAndCheckedIn,
    _ => checkedIn,
  };
}

/// The result of one scan.
class ScanResult extends Equatable {
  const ScanResult(this.outcome);

  final ScanOutcome outcome;

  @override
  List<Object?> get props => [outcome];
}
