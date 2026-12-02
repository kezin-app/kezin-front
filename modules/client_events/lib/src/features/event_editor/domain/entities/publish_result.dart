import 'package:equatable/equatable.dart';

/// What the server answered to a publication (BRQ-04 S1.5, S4): the new
/// event and whether it waits for the moderator.
class PublishResult extends Equatable {
  const PublishResult({
    required this.eventId,
    required this.underReview,
    this.warnings = const [],
  });

  final String eventId;

  /// A Public Event during the pilot shows "Under review" (AC9); a Private
  /// Event is Published (AC1).
  final bool underReview;

  /// Non-blocking warnings, e.g. "The place is closed at this time" (A19).
  final List<String> warnings;

  @override
  List<Object?> get props => [eventId, underReview, warnings];
}
