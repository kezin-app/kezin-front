import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/get_event_review_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'event_review_event.dart';
part 'event_review_state.dart';

@injectable
class EventReviewBloc extends Bloc<EventReviewEvent, EventReviewState> {
  EventReviewBloc(this._getEventReviewUseCase)
    : super(const EventReviewState()) {
    on<EventReviewStartedEvent>(
      (event, emit) => _load(event.eventId, emit),
    );
    on<EventReviewRefreshedEvent>((event, emit) {
      final eventId = state.eventId;
      return eventId == null ? Future<void>.value() : _load(eventId, emit);
    });
  }

  final GetEventReviewUseCase _getEventReviewUseCase;

  Future<void> _load(String eventId, Emitter<EventReviewState> emit) async {
    if (state.status.isLoading) return;
    emit(
      EventReviewState(
        status: const StateStatus.loading(),
        eventId: eventId,
        review: state.review,
      ),
    );
    final result = await _getEventReviewUseCase(GetEventReviewParams(eventId));
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        EventReviewState(
          status: StateStatus.error(failure),
          eventId: eventId,
          review: state.review,
        ),
      ),
      (review) => emit(
        EventReviewState(
          status: const StateStatus.success(),
          eventId: eventId,
          review: review,
        ),
      ),
    );
  }
}
