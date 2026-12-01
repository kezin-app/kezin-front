import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Events of a [SubmitBloc].
sealed class SubmitEvent<P> extends Equatable {
  const SubmitEvent();

  @override
  List<Object?> get props => const [];
}

/// Run the use case with [params].
final class SubmitRequestedEvent<P> extends SubmitEvent<P> {
  const SubmitRequestedEvent(this.params);

  final P params;

  @override
  List<Object?> get props => [params];
}

/// Forget the last result (a dialog opens again).
final class SubmitResetEvent<P> extends SubmitEvent<P> {
  const SubmitResetEvent();
}

/// State of a [SubmitBloc]: the status of the last submit and what it
/// returned.
final class SubmitState<R> extends Equatable {
  const SubmitState({this.status = const StateStatus.initial(), this.result});

  final StateStatus status;

  /// What the use case returned on success.
  final R? result;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, result];
}

/// A bloc that submits one form or action through one use case: the status
/// follows the request (the button shows its loading state), the result or
/// the failure stays until the next submit or reset. It holds no business
/// rule: the use case owns validation and orchestration.
abstract class SubmitBloc<P, R> extends Bloc<SubmitEvent<P>, SubmitState<R>> {
  SubmitBloc(UseCase<R, P> useCase)
    : _useCase = useCase,
      super(const SubmitState()) {
    on<SubmitRequestedEvent<P>>(_onRequested);
    on<SubmitResetEvent<P>>((event, emit) => emit(const SubmitState()));
  }

  final UseCase<R, P> _useCase;

  Future<void> _onRequested(
    SubmitRequestedEvent<P> event,
    Emitter<SubmitState<R>> emit,
  ) async {
    if (state.status.isLoading) return;
    emit(const SubmitState(status: StateStatus.loading()));
    final result = await _useCase(event.params);
    result.fold(
      (failure) => emit(SubmitState(status: StateStatus.error(failure))),
      (value) => emit(
        SubmitState(status: const StateStatus.success(), result: value),
      ),
    );
  }
}
