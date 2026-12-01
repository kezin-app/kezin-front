import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_event_page_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'event_page_bloc.freezed.dart';
part 'event_page_event.dart';
part 'event_page_state.dart';

/// One event page (BRQ-01 AC2, AC14, A20; BRQ-03 A8): maps events to states
/// and calls one use case. A second request while one runs is dropped. A
/// failure never leaves a stale event on screen.
@injectable
class EventPageBloc extends Bloc<EventPageEvent, EventPageState> {
  EventPageBloc(@factoryParam this.eventId, this._getEventPage)
    : super(const EventPageState()) {
    // `started` and `retried` load the same way and share one queue.
    on<EventPageEvent>(_onLoad, transformer: droppable());
  }

  /// The event this bloc loads.
  final String eventId;

  final GetEventPageUseCase _getEventPage;

  Future<void> _onLoad(
    EventPageEvent event,
    Emitter<EventPageState> emit,
  ) async {
    emit(const EventPageState(status: StateStatus.loading()));
    final result = await _getEventPage(GetEventPageParams(eventId));
    result.fold(
      (failure) => emit(EventPageState(status: StateStatus.error(failure))),
      (detail) => emit(
        EventPageState(status: const StateStatus.success(), event: detail),
      ),
    );
  }
}
