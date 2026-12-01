import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/usecases/list_parameters_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'parameters_event.dart';
part 'parameters_state.dart';

/// Parameters of the server configuration (BRQ-04 A14), one page at a time.
@injectable
class ParametersBloc extends Bloc<ParametersEvent, ParametersState> {
  ParametersBloc(this._useCase) : super(const ParametersState()) {
    on<ParametersStartedEvent>((event, emit) => _load(emit, 1));
    on<ParametersRefreshedEvent>((event, emit) => _load(emit, state.page));
    on<ParametersPageChangedEvent>((event, emit) => _load(emit, event.page));
  }

  final ListParametersUseCase _useCase;

  Future<void> _load(Emitter<ParametersState> emit, int page) async {
    final previous = state;
    emit(state.copyWith(status: const StateStatus.loading(), page: page));
    final result = await _useCase(page);
    result.fold(
      (failure) => emit(previous.copyWith(status: StateStatus.error(failure))),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          items: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
          canWrite: loaded.canWrite,
        ),
      ),
    );
  }
}
