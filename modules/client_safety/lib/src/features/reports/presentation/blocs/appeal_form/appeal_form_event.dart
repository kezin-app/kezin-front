part of 'appeal_form_bloc.dart';

@freezed
sealed class AppealFormEvent with _$AppealFormEvent {
  const factory AppealFormEvent.descriptionChanged(String text) =
      AppealFormDescriptionChanged;

  const factory AppealFormEvent.screenshotsRequested() =
      AppealFormScreenshotsRequested;

  const factory AppealFormEvent.screenshotRemoved(int index) =
      AppealFormScreenshotRemoved;

  const factory AppealFormEvent.submitted() = AppealFormSubmitted;
}
