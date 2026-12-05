part of 'guest_complaint_bloc.dart';

@freezed
sealed class GuestComplaintState with _$GuestComplaintState {
  const factory GuestComplaintState({
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,
    @Default([]) List<ReportCategory> categories,
    String? categoryCode,
    @Default('') String email,
    @Default('') String description,
    @Default(false) bool offline,
    DateTime? offlineDate,
    @Default(StateStatus.initial()) StateStatus submitStatus,

    /// Set once the server registered the complaint.
    GuestComplaintReceipt? receipt,
  }) = _GuestComplaintState;

  const GuestComplaintState._();

  bool get emailValid => GuestComplaintBloc.emailPattern.hasMatch(email.trim());

  bool get descriptionValid {
    final length = description.trim().length;
    return length >= ClientSafetyConstants.minDescription &&
        length <= ClientSafetyConstants.maxDescription;
  }

  bool get canSubmit =>
      categoryCode != null &&
      emailValid &&
      descriptionValid &&
      (!offline || offlineDate != null) &&
      !submitStatus.isLoading;
}
