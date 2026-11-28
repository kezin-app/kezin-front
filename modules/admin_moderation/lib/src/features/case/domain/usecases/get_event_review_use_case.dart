import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/event_review_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class GetEventReviewParams extends Equatable {
  const GetEventReviewParams(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}

/// Loads the review routing of the event of an `event_review` case: the
/// reasons, the deadlines, the state and the round (BRQ-04 S4; BRQ-13 R1,
/// R3). Every staff role may read it (Support included).
@lazySingleton
class GetEventReviewUseCase extends UseCase<EventReview, GetEventReviewParams> {
  GetEventReviewUseCase(this._repository);

  final EventReviewRepository _repository;

  @override
  FutureEither<EventReview> call(GetEventReviewParams params) =>
      _repository.getReview(params.eventId);
}
