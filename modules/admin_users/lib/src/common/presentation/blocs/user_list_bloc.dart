import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class UserListEvent extends Equatable {
  const UserListEvent();

  @override
  List<Object?> get props => const [];
}

/// The screen opened; [scope] is what the list belongs to (a user id), or
/// null for a list of the whole system.
final class UserListStartedEvent extends UserListEvent {
  const UserListStartedEvent({this.scope});

  final String? scope;

  @override
  List<Object?> get props => [scope];
}

/// Reload the current page. [fromButton] is true when the Refresh button
/// asked for it: that button then shows the progress, not the list.
final class UserListRefreshedEvent extends UserListEvent {
  const UserListRefreshedEvent({this.fromButton = false});

  final bool fromButton;

  @override
  List<Object?> get props => [fromButton];
}

/// Show the 1-based [page].
final class UserListPageChangedEvent extends UserListEvent {
  const UserListPageChangedEvent(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}

/// A list of a screen: loading, the [data] of the page on screen (kept while
/// a reload runs or fails) or a failure.
final class UserListState<T> extends Equatable {
  const UserListState({
    this.status = const StateStatus.initial(),
    this.scope,
    this.page = 1,
    this.data,
    this.refreshing = false,
  });

  final StateStatus status;
  final String? scope;
  final int page;
  final T? data;

  /// The running reload was asked for by the Refresh button.
  final bool refreshing;

  Failure? get failure => switch (status) {
    ErrorStateStatus(:final failure) => failure,
    _ => null,
  };

  @override
  List<Object?> get props => [status, scope, page, data, refreshing];
}

/// The base of a bloc that reads one paged list through one use case: it
/// maps events to states and nothing else. An answer to an older request is
/// dropped.
abstract class UserListBloc<T> extends Bloc<UserListEvent, UserListState<T>> {
  UserListBloc() : super(UserListState<T>()) {
    on<UserListStartedEvent>(
      (event, emit) => _load(emit, scope: event.scope, page: 1),
    );
    on<UserListRefreshedEvent>(
      (event, emit) => _load(emit, refreshing: event.fromButton),
    );
    on<UserListPageChangedEvent>(
      (event, emit) => _load(emit, page: event.page),
    );
  }

  /// Calls the bloc's one use case for [page] of [scope].
  Future<Either<Failure, T>> fetch({required int page, String? scope});

  int _request = 0;

  Future<void> _load(
    Emitter<UserListState<T>> emit, {
    String? scope,
    int? page,
    bool refreshing = false,
  }) async {
    final id = ++_request;
    final nextScope = scope ?? state.scope;
    final nextPage = page ?? state.page;
    emit(
      UserListState<T>(
        status: const StateStatus.loading(),
        scope: nextScope,
        page: nextPage,
        data: scope == null ? state.data : null,
        refreshing: refreshing,
      ),
    );
    final result = await fetch(page: nextPage, scope: nextScope);
    if (emit.isDone || id != _request) return;
    result.fold(
      (failure) => emit(
        UserListState<T>(
          status: StateStatus.error(failure),
          scope: nextScope,
          page: nextPage,
          data: state.data,
        ),
      ),
      (data) => emit(
        UserListState<T>(
          status: const StateStatus.success(),
          scope: nextScope,
          page: nextPage,
          data: data,
        ),
      ),
    );
  }
}
