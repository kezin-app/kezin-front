import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/usecases/decide_age_review_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'age_review_decision_event.dart';
part 'age_review_decision_state.dart';

@injectable
class AgeReviewDecisionBloc
    extends Bloc<AgeReviewDecisionEvent, AgeReviewDecisionState> {
  AgeReviewDecisionBloc(this._decideAgeReviewUseCase)
    : super(const AgeReviewDecisionState()) {
    on<AgeReviewDecisionSubmittedEvent>(_decide);
    on<AgeReviewDecisionResetEvent>(
      (event, emit) => emit(const AgeReviewDecisionState()),
    );
  }

  final DecideAgeReviewUseCase _decideAgeReviewUseCase;

  Future<void> _decide(
    AgeReviewDecisionSubmittedEvent event,
    Emitter<AgeReviewDecisionState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const AgeReviewDecisionState(status: StateStatus.loading()));
    final result = await _decideAgeReviewUseCase(event.request);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(AgeReviewDecisionState(status: StateStatus.error(failure))),
      (review) => emit(
        AgeReviewDecisionState(
          status: const StateStatus.success(),
          decided: review,
        ),
      ),
    );
  }
}
