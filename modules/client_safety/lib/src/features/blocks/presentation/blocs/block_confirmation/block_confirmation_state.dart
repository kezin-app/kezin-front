part of 'block_confirmation_bloc.dart';

@freezed
sealed class BlockConfirmationState with _$BlockConfirmationState {
  const factory BlockConfirmationState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The block applied.
    @Default(false) bool blocked,

    /// The block was taken back with Undo.
    @Default(false) bool undone,
  }) = _BlockConfirmationState;
}
