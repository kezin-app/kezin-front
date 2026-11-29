part of 'age_review_decision_bloc.dart';

sealed class AgeReviewDecisionEvent extends Equatable {
  const AgeReviewDecisionEvent();

  @override
  List<Object?> get props => const [];
}

final class AgeReviewDecisionSubmittedEvent extends AgeReviewDecisionEvent {
  const AgeReviewDecisionSubmittedEvent(this.request);

  final AgeReviewDecisionRequest request;

  @override
  List<Object?> get props => [request];
}

/// Forget the last result: the dialog opens clean.
final class AgeReviewDecisionResetEvent extends AgeReviewDecisionEvent {
  const AgeReviewDecisionResetEvent();
}
