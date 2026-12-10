import 'package:admin_users/src/features/user_search/domain/entities/admin_user_summary.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_query.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_status_filter.dart';
import 'package:admin_users/src/features/user_search/domain/usecases/search_users_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'user_search_event.dart';
part 'user_search_state.dart';

@injectable
class UserSearchBloc extends Bloc<UserSearchEvent, UserSearchState> {
  UserSearchBloc(this._searchUsersUseCase) : super(const UserSearchState()) {
    on<UserSearchStartedEvent>((event, emit) => _load(emit));
    on<UserSearchRefreshedEvent>(
      (event, emit) => _load(emit, refreshing: event.fromButton),
    );
    on<UserSearchSubmittedEvent>(
      (event, emit) => _load(
        emit,
        query: state.query.copyWith(text: event.text.trim()),
        page: 1,
      ),
    );
    on<UserSearchByChangedEvent>((event, emit) {
      final query = state.query.copyWith(searchBy: event.searchBy);
      return state.query.hasText
          ? _load(emit, query: query, page: 1)
          : Future<void>.sync(() => emit(state.copyWith(query: query)));
    });
    on<UserSearchStatusChangedEvent>(
      (event, emit) => _load(
        emit,
        query: state.query.copyWith(status: event.status),
        page: 1,
      ),
    );
    on<UserSearchPageChangedEvent>(
      (event, emit) => _load(emit, page: event.page),
    );
  }

  final SearchUsersUseCase _searchUsersUseCase;

  /// Tells the newest request from an older one still in flight, whose
  /// answer is dropped.
  int _request = 0;

  Future<void> _load(
    Emitter<UserSearchState> emit, {
    UserSearchQuery? query,
    int? page,
    bool refreshing = false,
  }) async {
    final id = ++_request;
    final nextQuery = query ?? state.query;
    final nextPage = page ?? state.page;
    final previousPage = state.page;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        refreshing: refreshing,
        query: nextQuery,
        page: nextPage,
        // Rows of another search never stay under the new one.
        users: query == null ? null : const [],
        totalPages: query == null ? null : 1,
        totalItems: query == null ? null : 0,
      ),
    );
    final result = await _searchUsersUseCase(
      SearchUsersParams(query: nextQuery, page: nextPage),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      // The rows on screen are still the previous page's.
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), page: previousPage),
      ),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          users: loaded.items,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
        ),
      ),
    );
  }
}
