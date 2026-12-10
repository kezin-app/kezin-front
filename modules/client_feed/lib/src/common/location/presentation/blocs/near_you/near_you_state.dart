part of 'near_you_bloc.dart';

/// The sheet the screen shows next.
enum NearYouPrompt { none, explanation, districtPicker }

@freezed
sealed class NearYouState with _$NearYouState {
  const factory NearYouState({
    /// The approximate position, in memory only.
    ApproximateLocation? location,

    /// The district chosen by the person, kept on the device.
    NearYouDistrict? district,

    @Default(NearYouPrompt.none) NearYouPrompt prompt,

    /// Denied permanently: the banner "Open settings" shows.
    @Default(false) bool settingsNeeded,

    /// The permission or the position is being asked for.
    @Default(false) bool working,
  }) = _NearYouState;

  const NearYouState._();

  /// What the feed sends: the position when there is one, else the district.
  NearYouSelection get selection {
    final location = this.location;
    if (location != null) return NearYouPoint(location);
    final district = this.district;
    if (district != null) return NearYouInDistrict(district.id);
    return const NearYouNothing();
  }
}
