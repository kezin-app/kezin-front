import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/decide_appeal_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'appeal_decision_event.dart';
part 'appeal_decision_state.dart';

@injectable
class AppealDecisionBloc
    extends Bloc<AppealDecisionEvent, AppealDecisionState> {
  AppealDecisionBloc(this._decideAppealUseCase)
    : super(const AppealDecisionState()) {
    on<AppealDecisionSubmittedEvent>(_decide);
    on<AppealDecisionResetEvent>(
      (event, emit) => emit(const AppealDecisionState()),
    );
  }

  final DecideAppealUseCase _decideAppealUseCase;

  Future<void> _decide(
    AppealDecisionSubmittedEvent event,
    Emitter<AppealDecisionState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const AppealDecisionState(status: StateStatus.loading()));
    final result = await _decideAppealUseCase(event.params);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(AppealDecisionState(status: StateStatus.error(failure))),
      (detail) => emit(
        AppealDecisionState(
          status: const StateStatus.success(),
          decided: detail,
        ),
      ),
    );
  }
}
