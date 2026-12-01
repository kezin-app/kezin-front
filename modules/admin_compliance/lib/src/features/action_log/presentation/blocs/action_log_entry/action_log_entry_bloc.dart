import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/domain/usecases/get_action_log_entry_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'action_log_entry_event.dart';
part 'action_log_entry_state.dart';

/// One entry of the action log, read when its row is opened (BRQ-13 R6).
@injectable
class ActionLogEntryBloc
    extends Bloc<ActionLogEntryEvent, ActionLogEntryState> {
  ActionLogEntryBloc(this._getActionLogEntryUseCase)
    : super(const ActionLogEntryState()) {
    on<ActionLogEntryOpenedEvent>(_onOpened);
  }

  final GetActionLogEntryUseCase _getActionLogEntryUseCase;

  Future<void> _onOpened(
    ActionLogEntryOpenedEvent event,
    Emitter<ActionLogEntryState> emit,
  ) async {
    emit(const ActionLogEntryState(status: StateStatus.loading()));
    final result = await _getActionLogEntryUseCase(event.entryId);
    result.fold(
      (failure) =>
          emit(ActionLogEntryState(status: StateStatus.error(failure))),
      (entry) => emit(
        ActionLogEntryState(status: const StateStatus.success(), entry: entry),
      ),
    );
  }
}
