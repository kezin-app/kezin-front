import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/domain/usecases/create_stop_word_use_case.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_mutation_state.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'stop_word_create_event.dart';

@injectable
class StopWordCreateBloc
    extends Bloc<StopWordCreateEvent, StopWordMutationState> {
  StopWordCreateBloc(this._createStopWordUseCase)
    : super(const StopWordMutationState()) {
    on<StopWordCreateSubmittedEvent>(_submit);
    on<StopWordCreateResetEvent>(
      (event, emit) => emit(const StopWordMutationState()),
    );
  }

  final CreateStopWordUseCase _createStopWordUseCase;

  Future<void> _submit(
    StopWordCreateSubmittedEvent event,
    Emitter<StopWordMutationState> emit,
  ) async {
    // One request at a time: a second tap while one runs is ignored.
    if (state.status.isLoading) return;
    emit(const StopWordMutationState(status: StateStatus.loading()));
    final result = await _createStopWordUseCase(event.request);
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
