import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/get_unread_staff_alert_count_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'staff_alerts_badge_event.dart';
part 'staff_alerts_badge_state.dart';

/// The unread alert count of the sidebar badge (BRQ-13 A2). A failed reload
/// keeps the last count, so a short outage does not hide the badge.
@injectable
class StaffAlertsBadgeBloc
    extends Bloc<StaffAlertsBadgeEvent, StaffAlertsBadgeState> {
  StaffAlertsBadgeBloc(this._getUnreadStaffAlertCountUseCase)
    : super(const StaffAlertsBadgeState()) {
    on<StaffAlertsBadgeRefreshedEvent>(_refresh);
  }

  final GetUnreadStaffAlertCountUseCase _getUnreadStaffAlertCountUseCase;

  Future<void> _refresh(
    StaffAlertsBadgeRefreshedEvent event,
    Emitter<StaffAlertsBadgeState> emit,
  ) async {
    final result = await _getUnreadStaffAlertCountUseCase(const NoParams());
    if (emit.isDone) return;
    result.fold(
      // A failed reload keeps the last count and shows nothing new.
      (failure) {},
      (count) => emit(
        StaffAlertsBadgeState(count: count, answers: state.answers + 1),
      ),
    );
  }
}
