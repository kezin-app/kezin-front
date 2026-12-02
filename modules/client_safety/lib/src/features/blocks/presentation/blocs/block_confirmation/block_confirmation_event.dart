part of 'block_confirmation_bloc.dart';

@freezed
sealed class BlockConfirmationEvent with _$BlockConfirmationEvent {
  /// "Block" was confirmed.
  const factory BlockConfirmationEvent.confirmed() = BlockConfirmed;

  /// "Undo" after the block (5 s).
  const factory BlockConfirmationEvent.undone() = BlockUndone;
}
