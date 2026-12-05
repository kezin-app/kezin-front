import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/features/reports/domain/entities/automated_decision.dart';
import 'package:client_safety/src/features/reports/domain/usecases/get_automated_decision_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'automated_decision_bloc.freezed.dart';
part 'automated_decision_event.dart';
part 'automated_decision_state.dart';

/// The notice of an automated measure about the user (BRQ-11 S4, R7, AC8).
/// [AutomatedDecisionStarted] also reloads it after an appeal was filed.
@injectable
class AutomatedDecisionBloc
    extends Bloc<AutomatedDecisionEvent, AutomatedDecisionState> {
  AutomatedDecisionBloc(@factoryParam this.decisionId, this._get)
    : super(const AutomatedDecisionState()) {
    on<AutomatedDecisionStarted>(_onStarted, transformer: restartable());
  }

  final String decisionId;
  final GetAutomatedDecisionUseCase _get;

  Future<void> _onStarted(
    AutomatedDecisionStarted event,
    Emitter<AutomatedDecisionState> emit,
  ) async {
    // A retry keeps the error on screen; its Retry button shows the load.
    emit(
      state.status.isError
          ? state.copyWith(retrying: true)
          : state.copyWith(status: const StateStatus.loading()),
    );
    final result = await _get(decisionId);
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), retrying: false),
      ),
      (value) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          retrying: false,
          decision: value,
        ),
      ),
    );
  }
}
