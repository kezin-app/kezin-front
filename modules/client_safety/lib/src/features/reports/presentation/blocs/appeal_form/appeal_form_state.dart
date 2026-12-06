part of 'appeal_form_bloc.dart';

@freezed
sealed class AppealFormState with _$AppealFormState {
  const factory AppealFormState({
    required String idempotencyKey,
    @Default('') String description,
    @Default(StateStatus.initial()) StateStatus status,
    @Default([]) List<AppPickedFile> files,

    /// The appeal case, once the server created it.
    ReportReceipt? receipt,
  }) = _AppealFormState;

  const AppealFormState._();

  /// The context is optional; when given it needs 20-1 000 characters.
  bool get descriptionValid {
    final length = description.trim().length;
    return length == 0 ||
        (length >= ClientSafetyConstants.minDescription &&
            length <= ClientSafetyConstants.maxDescription);
  }
}
