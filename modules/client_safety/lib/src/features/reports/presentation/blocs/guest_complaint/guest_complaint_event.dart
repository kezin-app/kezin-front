part of 'guest_complaint_bloc.dart';

@freezed
sealed class GuestComplaintEvent with _$GuestComplaintEvent {
  const factory GuestComplaintEvent.started() = GuestComplaintStarted;

  const factory GuestComplaintEvent.categoryChosen(String code) =
      GuestComplaintCategoryChosen;

  const factory GuestComplaintEvent.emailChanged(String text) =
      GuestComplaintEmailChanged;

  const factory GuestComplaintEvent.descriptionChanged(String text) =
      GuestComplaintDescriptionChanged;

  const factory GuestComplaintEvent.offlineChanged({required bool value}) =
      GuestComplaintOfflineChanged;

  const factory GuestComplaintEvent.offlineDateChanged(DateTime? date) =
      GuestComplaintOfflineDateChanged;

  const factory GuestComplaintEvent.submitted() = GuestComplaintSubmitted;
}
