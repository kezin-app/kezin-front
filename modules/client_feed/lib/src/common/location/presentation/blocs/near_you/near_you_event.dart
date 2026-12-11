part of 'near_you_bloc.dart';

@freezed
sealed class NearYouEvent with _$NearYouEvent {
  /// Reads the chosen district and checks the permission silently.
  const factory NearYouEvent.started() = _Started;

  /// The person used "near you".
  const factory NearYouEvent.tapped() = _Tapped;

  /// The app came back to the foreground (for example from the settings):
  /// the permission is read again, silently.
  const factory NearYouEvent.resumed() = _Resumed;

  /// "Allow" on the explanation.
  const factory NearYouEvent.explanationAccepted() = _ExplanationAccepted;

  /// "Not now" on the explanation, or it was closed.
  const factory NearYouEvent.explanationDismissed() = _ExplanationDismissed;

  const factory NearYouEvent.districtPicked(NearYouDistrict district) =
      _DistrictPicked;

  /// "Change district" of the feed: the picker opens.
  const factory NearYouEvent.districtChangeRequested() =
      _DistrictChangeRequested;

  /// The picker was closed without a choice.
  const factory NearYouEvent.pickerDismissed() = _PickerDismissed;

  /// The interface language changed (BRQ-14 AC2): the chosen district of
  /// [cityId] is named in [languageCode].
  const factory NearYouEvent.languageChanged({
    required String cityId,
    required String languageCode,
  }) = _LanguageChanged;

  /// "Open settings" of the banner.
  const factory NearYouEvent.settingsRequested() = _SettingsRequested;
}
