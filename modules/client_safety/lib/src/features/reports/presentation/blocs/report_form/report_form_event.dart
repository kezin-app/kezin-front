part of 'report_form_bloc.dart';

@freezed
sealed class ReportFormEvent with _$ReportFormEvent {
  /// The form opened (or Retry): load the categories of the target.
  const factory ReportFormEvent.started() = ReportFormStarted;

  const factory ReportFormEvent.categoryChosen(String code) =
      ReportFormCategoryChosen;

  const factory ReportFormEvent.descriptionChanged(String text) =
      ReportFormDescriptionChanged;

  const factory ReportFormEvent.offlineChanged({required bool value}) =
      ReportFormOfflineChanged;

  const factory ReportFormEvent.offlineDateChanged(DateTime? date) =
      ReportFormOfflineDateChanged;

  const factory ReportFormEvent.contactChanged({required bool value}) =
      ReportFormContactChanged;

  /// "Add screenshots" was tapped.
  const factory ReportFormEvent.screenshotsRequested() =
      ReportFormScreenshotsRequested;

  const factory ReportFormEvent.screenshotRemoved(int index) =
      ReportFormScreenshotRemoved;

  /// Submit was tapped.
  const factory ReportFormEvent.submitted() = ReportFormSubmitted;

  /// "I am the person in this photo and object" (BRQ-11 S5 step 1).
  const factory ReportFormEvent.depictedChanged({required bool value}) =
      ReportFormDepictedChanged;

  /// "Also block this user" (a message report).
  const factory ReportFormEvent.blockChanged({required bool value}) =
      ReportFormBlockChanged;
}
