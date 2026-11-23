import 'package:design_system/src/foundation/icons/kezin_icons.dart';

/// Figma property `Tone` of the Alert types of `Mobile/BottomSheet` and
/// `Desktop/Dialog`: the status icon of the 64 dp `Icon Badge` and its
/// colour (`Brand`, `Primary`, `Tertiary`, `Error`, tint at 12 %).
enum KezinOverlayTone {
  info(KezinIcons.info),
  success(KezinIcons.statusSuccess),
  warning(KezinIcons.warning),
  error(KezinIcons.statusError);

  const KezinOverlayTone(this.icon);

  /// The Figma `Status Icon` of the tone.
  final KezinIcons icon;
}
