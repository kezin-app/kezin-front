import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/list_calendar_days_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'calendar_event.dart';
part 'calendar_state.dart';

/// Calendar of the server configuration (BRQ-04 A14; BRQ-13 R2), one page at a
/// time.
@injectable
class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  CalendarBloc(this._useCase) : super(const CalendarState()) {
    on<CalendarStartedEvent>((event, emit) => _load(emit, 1));
    on<CalendarRefreshedEvent>((event, emit) => _load(emit, state.page));
    on<CalendarPageChangedEvent>((event, emit) => _load(emit, event.page));
  }

  final ListCalendarDaysUseCase _useCase;

  Future<void> _load(Emitter<CalendarState> emit, int page) async {
    final previous = state;
    emit(state.copyWith(status: const StateStatus.loading(), page: page));
    final result = await _useCase(page);
    result.fold(
      (failure) => emit(previous.copyWith(status: StateStatus.error(failure))),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          items: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          canWrite: loaded.canWrite,
        ),
      ),
    );
  }
}
