import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/load_user_tab_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'user_tab_event.dart';
part 'user_tab_state.dart';

/// One list of the profile; every tab has its own bloc, so each has its
/// own loading, empty and error state (BRQ-13 S3 step 2).
@injectable
class UserTabBloc extends Bloc<UserTabEvent, UserTabState> {
  UserTabBloc(this._loadUserTabUseCase) : super(const UserTabState()) {
    on<UserTabStartedEvent>(
      (event, emit) => _load(
        emit,
        userId: event.userId,
        tab: event.tab,
        page: 1,
        fresh: true,
      ),
    );
    on<UserTabChangedEvent>(
      (event, emit) => _load(
        emit,
        userId: state.userId,
        tab: event.tab,
        page: 1,
        fresh: true,
      ),
    );
    on<UserTabPageChangedEvent>(
      (event, emit) => _load(
        emit,
        userId: state.userId,
        tab: state.tab,
        page: event.page,
        fresh: false,
      ),
    );
    on<UserTabRefreshedEvent>(
      (event, emit) => _load(
        emit,
        userId: state.userId,
        tab: state.tab,
        page: state.page,
        fresh: false,
      ),
    );
  }

  final LoadUserTabUseCase _loadUserTabUseCase;

  int _request = 0;

  Future<void> _load(
    Emitter<UserTabState> emit, {
    required String userId,
    required UserProfileTab? tab,
    required int page,
    required bool fresh,
  }) async {
    if (tab == null) return;
    final id = ++_request;
    final previousPage = state.page;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        userId: userId,
        tab: tab,
        page: page,
        rows: fresh ? const [] : null,
        totalPages: fresh ? 1 : null,
        totalItems: fresh ? 0 : null,
      ),
    );
    final result = await _loadUserTabUseCase(
      LoadUserTabParams(userId: userId, tab: tab, page: page),
    );
    if (id != _request || emit.isDone) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), page: previousPage),
      ),
      (loaded) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          rows: loaded.rows,
          page: loaded.page,
          totalPages: loaded.totalPages,
          totalItems: loaded.totalItems,
        ),
      ),
    );
  }
}
