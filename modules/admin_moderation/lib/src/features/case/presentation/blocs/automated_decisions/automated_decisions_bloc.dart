import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_automated_decisions_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'automated_decisions_event.dart';
part 'automated_decisions_state.dart';

@injectable
class AutomatedDecisionsBloc
    extends Bloc<AutomatedDecisionsEvent, AutomatedDecisionsState> {
  AutomatedDecisionsBloc(this._listAutomatedDecisionsUseCase)
    : super(const AutomatedDecisionsState()) {
    on<AutomatedDecisionsStartedEvent>(
      (event, emit) => _load(event.userId, emit),
    );
    on<AutomatedDecisionsRefreshedEvent>((event, emit) {
      final userId = state.userId;
      return userId == null ? Future<void>.value() : _load(userId, emit);
    });
  }

  final ListAutomatedDecisionsUseCase _listAutomatedDecisionsUseCase;

  Future<void> _load(
    String userId,
    Emitter<AutomatedDecisionsState> emit,
  ) async {
    if (state.status.isLoading) return;
    emit(
      AutomatedDecisionsState(
        status: const StateStatus.loading(),
        userId: userId,
        decisions: state.decisions,
      ),
    );
    final result = await _listAutomatedDecisionsUseCase(
      ListAutomatedDecisionsParams(userId),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        AutomatedDecisionsState(
          status: StateStatus.error(failure),
          userId: userId,
          decisions: state.decisions,
        ),
      ),
      (decisions) => emit(
        AutomatedDecisionsState(
          status: const StateStatus.success(),
          userId: userId,
          decisions: decisions,
        ),
      ),
    );
  }
}
