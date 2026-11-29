part of 'age_review_decision_bloc.dart';

final class AgeReviewDecisionState extends Equatable {
  const AgeReviewDecisionState({
    this.status = const StateStatus.initial(),
    this.decided,
  });

  final StateStatus status;

  /// What the last successful decision left behind.
  final AgeReview? decided;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, decided];
}
