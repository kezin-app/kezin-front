part of 'event_review_bloc.dart';

sealed class EventReviewEvent extends Equatable {
  const EventReviewEvent();

  @override
  List<Object?> get props => const [];
}

/// Load the review of the event of the case.
final class EventReviewStartedEvent extends EventReviewEvent {
  const EventReviewStartedEvent(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}

/// Read the review again (a decision, a conflict or a reload of the case).
final class EventReviewRefreshedEvent extends EventReviewEvent {
  const EventReviewRefreshedEvent();
}
