import 'package:equatable/equatable.dart';

/// One event of the "Saved" tab of My events (Q-SAVE).
class SavedEvent extends Equatable {
  const SavedEvent({
    required this.eventId,
    required this.title,
    required this.state,
    required this.startAt,
    required this.endAt,
    required this.location,
    required this.seatsLeft,
    required this.isFull,
    this.coverUrl,
    this.coverAlt,
    this.going = false,
  });

  final String eventId;
  final String title;

  /// The event state (`published`, `cancelled`, `completed`, `hidden`, ...),
  /// read as a plain string so an unknown value never fails the list.
  final String state;
  final DateTime startAt;
  final DateTime endAt;

  /// The place text allowed for the caller.
  final String location;
  final int seatsLeft;
  final bool isFull;
  final String? coverUrl;
  final String? coverAlt;

  /// The caller has joined the event.
  final bool going;

  bool get isCancelled => state == 'cancelled';
  bool get isHidden => state == 'hidden';

  /// The event is over: completed, or its end has passed at [now].
  bool isEndedAt(DateTime now) => state == 'completed' || !endAt.isAfter(now);

  @override
  List<Object?> get props => [
    eventId,
    title,
    state,
    startAt,
    endAt,
    location,
    seatsLeft,
    isFull,
    coverUrl,
    coverAlt,
    going,
  ];
}
