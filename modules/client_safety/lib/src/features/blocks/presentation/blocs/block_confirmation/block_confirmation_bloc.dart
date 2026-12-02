import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_safety/src/features/blocks/domain/usecases/block_user_use_case.dart';
import 'package:client_safety/src/features/blocks/domain/usecases/unblock_user_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'block_confirmation_bloc.freezed.dart';
part 'block_confirmation_event.dart';
part 'block_confirmation_state.dart';

/// Blocking one person (BRQ-11 S3 steps 1-2): the block applies at once and
/// can be undone.
@injectable
class BlockConfirmationBloc
    extends Bloc<BlockConfirmationEvent, BlockConfirmationState> {
  BlockConfirmationBloc(@factoryParam this.userId, this._block, this._unblock)
    : super(const BlockConfirmationState()) {
    on<BlockConfirmed>(_onConfirmed, transformer: droppable());
    on<BlockUndone>(_onUndone, transformer: droppable());
  }

  final String userId;
  final BlockUserUseCase _block;
  final UnblockUserUseCase _unblock;

  Future<void> _onConfirmed(
    BlockConfirmed event,
    Emitter<BlockConfirmationState> emit,
  ) async {
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _block(userId);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (_) => emit(
        state.copyWith(status: const StateStatus.success(), blocked: true),
      ),
    );
  }

  Future<void> _onUndone(
    BlockUndone event,
    Emitter<BlockConfirmationState> emit,
  ) async {
    final result = await _unblock(userId);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (_) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          blocked: false,
          undone: true,
        ),
      ),
    );
  }
}
