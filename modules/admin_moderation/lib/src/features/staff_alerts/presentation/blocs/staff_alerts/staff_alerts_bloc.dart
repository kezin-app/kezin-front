import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/list_staff_alerts_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'staff_alerts_event.dart';
part 'staff_alerts_state.dart';

/// The list of staff alerts (BRQ-13 A2): newest first, one page at a time,
/// all or unread only.
@injectable
class StaffAlertsBloc extends Bloc<StaffAlertsEvent, StaffAlertsState> {
  StaffAlertsBloc(this._listStaffAlertsUseCase)
    : super(const StaffAlertsState()) {
    on<StaffAlertsStartedEvent>((event, emit) => _load(emit, 1, false));
    on<StaffAlertsRefreshedEvent>(
      (event, emit) => _load(emit, state.page, state.unreadOnly),
    );
    on<StaffAlertsPageChangedEvent>(
      (event, emit) => _load(emit, event.page, state.unreadOnly),
    );
    on<StaffAlertsFilterChangedEvent>(
      (event, emit) => _load(emit, 1, event.unreadOnly),
    );
  }

  final ListStaffAlertsUseCase _listStaffAlertsUseCase;

  /// Tells the newest request from an older one still in flight.
  int _request = 0;

  Future<void> _load(
    Emitter<StaffAlertsState> emit,
    int page,
    bool unreadOnly,
  ) async {
    final id = ++_request;
    final previous = state;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        page: page,
        unreadOnly: unreadOnly,
      ),
    );
    final result = await _listStaffAlertsUseCase(
      ListStaffAlertsParams(page: page, unreadOnly: unreadOnly),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        previous.copyWith(
          status: StateStatus.error(failure),
          unreadOnly: unreadOnly,
        ),
      ),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          items: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          unreadCount: loaded.unreadCount,
        ),
      ),
    );
  }
}
