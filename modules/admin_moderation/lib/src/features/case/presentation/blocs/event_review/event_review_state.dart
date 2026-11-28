part of 'event_review_bloc.dart';

final class EventReviewState extends Equatable {
  const EventReviewState({
    this.status = const StateStatus.initial(),
    this.eventId,
    this.review,
  });

  final StateStatus status;
  final String? eventId;

  /// The review on screen; it stays while a reload runs or fails.
  final EventReview? review;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, eventId, review];
}
