import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What one mutating request left behind: loading, a failure, or the
/// [result] the server answered with.
final class UserMutationState<T> extends Equatable {
  const UserMutationState({
    this.status = const StateStatus.initial(),
    this.result,
  });

  final StateStatus status;
  final T? result;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, result];
}

/// Submit the request with [params].
final class UserMutationSubmittedEvent<P> extends Equatable {
  const UserMutationSubmittedEvent(this.params);

  final P params;

  @override
  List<Object?> get props => [params];
}

/// A bloc of one mutating request: it receives the event, calls its one use
/// case and emits the result (BRQ-13 R6). A second submit while one runs is
/// ignored. Each dialog creates its own bloc, so it opens clean.
abstract class UserMutationBloc<P, T>
    extends Bloc<UserMutationSubmittedEvent<P>, UserMutationState<T>> {
  UserMutationBloc(UseCase<T, P> useCase)
    : _useCase = useCase,
      super(UserMutationState<T>()) {
    on<UserMutationSubmittedEvent<P>>(_submit);
  }

  final UseCase<T, P> _useCase;

  Future<void> _submit(
    UserMutationSubmittedEvent<P> event,
    Emitter<UserMutationState<T>> emit,
  ) async {
    if (state.status.isLoading) return;
    emit(UserMutationState<T>(status: const StateStatus.loading()));
    final result = await _useCase(event.params);
    if (emit.isDone) return;
    result.fold(
      (failure) =>
          emit(UserMutationState<T>(status: StateStatus.error(failure))),
      (value) => emit(
        UserMutationState<T>(
          status: const StateStatus.success(),
          result: value,
        ),
      ),
    );
  }
}
