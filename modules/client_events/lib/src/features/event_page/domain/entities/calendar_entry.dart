import 'package:equatable/equatable.dart';

/// What "Add to calendar" hands to the OS calendar dialog (BRQ-08 S3): the
/// entry is not stored on the servers of the app (R6).
class CalendarEntry extends Equatable {
  const CalendarEntry({
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.link,
    this.location,
  });

  final String title;
  final DateTime startAt;
  final DateTime endAt;

  /// The place allowed for the viewer's access level; null when none.
  final String? location;

  /// The event link, in the notes of the entry.
  final String link;

  @override
  List<Object?> get props => [title, startAt, endAt, location, link];
}
