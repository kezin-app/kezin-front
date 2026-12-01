import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/usecases/list_events_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'events_event.dart';
part 'events_state.dart';

/// The event lookup (BRQ-13 S3 steps 1-2): one page at a time for the
/// current search, filters and sort.
@injectable
class EventsBloc extends Bloc<EventsEvent, EventsState> {
  EventsBloc(
    this._listEventsUseCase, {
    @ignoreParam DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const EventsState()) {
    on<EventsStartedEvent>((event, emit) => _load(emit, 1, state.filter));
    on<EventsRefreshedEvent>(
      (event, emit) => _load(emit, state.page, state.filter),
    );
    on<EventsPageChangedEvent>(
      (event, emit) => _load(emit, event.page, state.filter),
    );
    on<EventsFilterChangedEvent>(
      (event, emit) => _load(emit, 1, event.filter),
    );
    on<EventsSortChangedEvent>(
      (event, emit) => _load(emit, 1, state.filter.sortedBy(event.key)),
    );
  }

  final ListEventsUseCase _listEventsUseCase;
  final DateTime Function() _now;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<EventsState> emit,
    int page,
    EventFilter filter,
  ) async {
    final id = ++_request;
    final previous = state;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        page: page,
        filter: filter,
      ),
    );
    final result = await _listEventsUseCase(
      ListEventsParams(page: page, filter: filter),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        previous.copyWith(status: StateStatus.error(failure), filter: filter),
      ),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          items: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          loadedAt: _now(),
        ),
      ),
    );
  }
}
