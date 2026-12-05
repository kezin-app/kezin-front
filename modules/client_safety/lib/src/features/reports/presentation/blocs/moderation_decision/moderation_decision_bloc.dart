import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/features/reports/domain/entities/moderation_decision.dart';
import 'package:client_safety/src/features/reports/domain/usecases/get_moderation_decision_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'moderation_decision_bloc.freezed.dart';
part 'moderation_decision_event.dart';
part 'moderation_decision_state.dart';

/// The notice of a moderation action about the user (BRQ-11 4.2, AC6).
@injectable
class ModerationDecisionBloc
    extends Bloc<ModerationDecisionEvent, ModerationDecisionState> {
  ModerationDecisionBloc(@factoryParam this.decisionId, this._get)
    : super(const ModerationDecisionState()) {
    on<ModerationDecisionStarted>(_onStarted, transformer: restartable());
  }

  final String decisionId;
  final GetModerationDecisionUseCase _get;

  Future<void> _onStarted(
    ModerationDecisionStarted event,
    Emitter<ModerationDecisionState> emit,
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
