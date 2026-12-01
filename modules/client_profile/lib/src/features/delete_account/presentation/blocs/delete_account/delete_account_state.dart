part of 'delete_account_bloc.dart';

@freezed
sealed class DeleteAccountState with _$DeleteAccountState {
  const factory DeleteAccountState({
    @Default(StateStatus.initial()) StateStatus previewStatus,

    /// The consequences; null until loaded.
    DeletionPreview? preview,

    /// The deletion request.
    @Default(StateStatus.initial()) StateStatus requestStatus,

    /// Set once the deletion is requested: the latest date of erasure.
    DeletionRequested? requested,
  }) = _DeleteAccountState;
}
