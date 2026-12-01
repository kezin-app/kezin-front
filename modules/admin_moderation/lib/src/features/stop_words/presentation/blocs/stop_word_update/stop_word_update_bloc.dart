import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/update_stop_word_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_mutation_state.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'stop_word_update_event.dart';

@injectable
class StopWordUpdateBloc
    extends Bloc<StopWordUpdateEvent, StopWordMutationState> {
  StopWordUpdateBloc(this._updateStopWordUseCase)
    : super(const StopWordMutationState()) {
    on<StopWordUpdateSubmittedEvent>(_submit);
    on<StopWordUpdateResetEvent>(
      (event, emit) => emit(const StopWordMutationState()),
    );
  }

  final UpdateStopWordUseCase _updateStopWordUseCase;

  Future<void> _submit(
    StopWordUpdateSubmittedEvent event,
    Emitter<StopWordMutationState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const StopWordMutationState(status: StateStatus.loading()));
    final result = await _updateStopWordUseCase(event.request);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(StopWordMutationState(status: StateStatus.error(failure))),
      (word) => emit(
        StopWordMutationState(
          status: const StateStatus.success(),
          saved: word,
        ),
      ),
    );
  }
}
