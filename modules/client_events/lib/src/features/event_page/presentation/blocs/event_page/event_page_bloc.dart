import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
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
    // `started` and `retried` load the same way; a second one while a load
    // runs is dropped.
    on<EventPageStarted>(_onLoad);
    on<EventPageRetried>(_onLoad);
    on<EventPageRefreshed>(_onRefresh, transformer: restartable());
    on<EventPageViewerChanged>(_onViewerChanged, transformer: restartable());
  }

  /// The event this bloc loads.
  final String eventId;

  final GetEventPageUseCase _getEventPage;

  /// Counts the viewer changes: an answer asked for an earlier viewer is
  /// discarded.
  int _generation = 0;

  Future<void> _onViewerChanged(
    EventPageViewerChanged event,
    Emitter<EventPageState> emit,
  ) {
    _generation++;
    _loading = false;
    return _onLoad(event, emit);
  }

  Future<void> _onRefresh(
    EventPageRefreshed event,
    Emitter<EventPageState> emit,
  ) async {
    final generation = _generation;
    final result = await _getEventPage(GetEventPageParams(eventId));
    if (generation != _generation) return;
    result.fold(
      (failure) {
        // A refresh that fails keeps the page; an event that is gone shows
        // its own state.
        if (failure is EventNotFoundFailure) {
          emit(EventPageState(status: StateStatus.error(failure)));
        }
      },
      (detail) => emit(
        EventPageState(status: const StateStatus.success(), event: detail),
      ),
    );
  }

  bool _loading = false;

  Future<void> _onLoad(
    EventPageEvent event,
    Emitter<EventPageState> emit,
  ) async {
    if (_loading) return;
    _loading = true;
    emit(
      state.status is ErrorStateStatus
          ? state.copyWith(retrying: true)
          : const EventPageState(status: StateStatus.loading()),
    );
    final generation = _generation;
    final result = await _getEventPage(GetEventPageParams(eventId));
    if (generation != _generation) return;
    _loading = false;
    result.fold(
      (failure) => emit(EventPageState(status: StateStatus.error(failure))),
      (detail) => emit(
        EventPageState(status: const StateStatus.success(), event: detail),
      ),
    );
  }
}
