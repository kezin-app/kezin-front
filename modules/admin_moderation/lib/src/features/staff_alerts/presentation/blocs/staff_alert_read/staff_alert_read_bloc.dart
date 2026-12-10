import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/mark_staff_alert_read_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'staff_alert_read_event.dart';
part 'staff_alert_read_state.dart';

/// Marks an alert read when staff open it (BRQ-13 A2).
@injectable
class StaffAlertReadBloc
    extends Bloc<StaffAlertReadEvent, StaffAlertReadState> {
  StaffAlertReadBloc(this._markStaffAlertReadUseCase)
    : super(const StaffAlertReadState()) {
    on<StaffAlertOpenedEvent>(_markRead);
  }

  final MarkStaffAlertReadUseCase _markStaffAlertReadUseCase;

  Future<void> _markRead(
    StaffAlertOpenedEvent event,
    Emitter<StaffAlertReadState> emit,
  ) async {
    emit(
      StaffAlertReadState(
        status: const StateStatus.loading(),
        alertId: event.alertId,
      ),
    );
    final result = await _markStaffAlertReadUseCase(event.alertId);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(
        StaffAlertReadState(
          status: StateStatus.error(failure),
          alertId: event.alertId,
        ),
      ),
      (alert) => emit(
        StaffAlertReadState(
          status: const StateStatus.success(),
          alertId: event.alertId,
          read: alert,
        ),
      ),
    );
  }
}
