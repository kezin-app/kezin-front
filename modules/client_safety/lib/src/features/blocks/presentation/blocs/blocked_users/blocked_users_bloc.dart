import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/features/blocks/domain/entities/blocked_user.dart';
import 'package:client_safety/src/features/blocks/domain/usecases/list_blocked_users_use_case.dart';
import 'package:client_safety/src/features/blocks/domain/usecases/unblock_user_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'blocked_users_bloc.freezed.dart';
part 'blocked_users_event.dart';
part 'blocked_users_state.dart';

/// Settings, Blocked users (BRQ-11 S3 step 2): the list and "Unblock".
@injectable
class BlockedUsersBloc extends Bloc<BlockedUsersEvent, BlockedUsersState> {
  BlockedUsersBloc(this._list, this._unblock)
    : super(const BlockedUsersState()) {
    on<BlockedUsersStarted>(_onStarted, transformer: restartable());
    on<BlockedUsersUnblocked>(_onUnblocked, transformer: droppable());
    on<BlockedUsersNoticeShown>(
      (event, emit) => emit(state.copyWith(failure: null)),
    );
  }

  final ListBlockedUsersUseCase _list;
  final UnblockUserUseCase _unblock;

  Future<void> _onStarted(
    BlockedUsersStarted event,
    Emitter<BlockedUsersState> emit,
  ) async {
    // A retry keeps the error on screen; its Retry button shows the load.
    emit(
      state.status.isError
          ? state.copyWith(retrying: true)
          : state.copyWith(status: const StateStatus.loading()),
    );
    final result = await _list(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(status: StateStatus.error(failure), retrying: false),
      ),
      (users) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          retrying: false,
          users: users,
        ),
      ),
    );
  }

  Future<void> _onUnblocked(
    BlockedUsersUnblocked event,
    Emitter<BlockedUsersState> emit,
  ) async {
    emit(state.copyWith(unblocking: event.userId));
    final result = await _unblock(event.userId);
    result.fold(
      (failure) => emit(state.copyWith(unblocking: null, failure: failure)),
      (_) => emit(
        state.copyWith(
          unblocking: null,
          users: [
            for (final user in state.users)
              if (user.userId != event.userId) user,
          ],
        ),
      ),
    );
  }
}
