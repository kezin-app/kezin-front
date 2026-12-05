part of 'report_form_bloc.dart';

@freezed
sealed class ReportFormState with _$ReportFormState {
  const factory ReportFormState({
    /// One per user action; a change of the content starts a new one.
    required String idempotencyKey,
    @Default(StateStatus.initial()) StateStatus loadStatus,
    @Default([]) List<ReportCategory> categories,
    String? categoryCode,
    @Default('') String description,
    @Default(false) bool offline,
    DateTime? offlineDate,
    @Default(false) bool contactAllowed,
    @Default(false) bool alsoBlock,
    @Default([]) List<AppPickedFile> files,
    @Default(StateStatus.initial()) StateStatus submitStatus,

    /// How the report left the device; null until it did.
    SubmitReportOutcome? outcome,
  }) = _ReportFormState;

  const ReportFormState._();

  /// The description must have 20 to 1 000 characters (A2).
  bool get descriptionValid {
    final length = description.trim().length;
    return length >= ReportFormBloc.minLength &&
        length <= ReportFormBloc.maxLength;
  }

  ReportCategory? get category {
    for (final item in categories) {
      if (item.code == categoryCode) return item;
    }
    return null;
  }

  bool get canSubmit =>
      category != null &&
      descriptionValid &&
      (!offline || offlineDate != null) &&
      !submitStatus.isLoading;
}
