import 'package:equatable/equatable.dart';

/// Where "Who was there" stands (contract `AttendanceCheckOffPhase`, BRQ-06
/// R3, A7), read from a plain string so an unknown value never fails a screen.
enum CheckOffPhase {
  beforeStart,
  marking,
  closed;

  static CheckOffPhase fromKey(String key) => switch (key) {
    'marking' => marking,
    'closed' => closed,
    _ => beforeStart,
  };
}

/// Whether the event counts as recorded (BRQ-06 4.6).
enum RecordingStatus {
  pending,
  recorded,
  notRecorded;

  static RecordingStatus fromKey(String key) => switch (key) {
    'recorded' => recorded,
    'not_recorded' => notRecorded,
    _ => pending,
  };
}

/// The Organizer's attendance counters (BRQ-06 S2 step 2, R8, R11, AC14,
/// AC15): [markedCount] of [totalCount], the Organizer included in both.
/// There is no percent anywhere.
class OrganizerAttendanceSummary extends Equatable {
  const OrganizerAttendanceSummary({
    required this.markedCount,
    required this.totalCount,
    required this.phase,
    required this.recordingStatus,
    required this.checkOffOpensAt,
    required this.checkOffClosesAt,
  });

  final int markedCount;
  final int totalCount;
  final CheckOffPhase phase;
  final RecordingStatus recordingStatus;
  final DateTime checkOffOpensAt;
  final DateTime checkOffClosesAt;

  @override
  List<Object?> get props => [
    markedCount,
    totalCount,
    phase,
    recordingStatus,
    checkOffOpensAt,
    checkOffClosesAt,
  ];
}
