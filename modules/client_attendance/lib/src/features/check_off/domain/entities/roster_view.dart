import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:equatable/equatable.dart';

/// What «Кто был» shows: every row ([items], the Organizer first, waitlisted
/// users never, BRQ-06 R3, R11, AC7) and the counters ([summary]).
class RosterView extends Equatable {
  const RosterView({required this.items, required this.summary});

  final List<RosterItem> items;
  final OrganizerAttendanceSummary summary;

  /// No row can change: after end + 24 h (A7, AC6).
  bool get isReadOnly =>
      summary.phase == CheckOffPhase.closed ||
      items.every((item) => !item.editable);

  @override
  List<Object?> get props => [items, summary];
}
