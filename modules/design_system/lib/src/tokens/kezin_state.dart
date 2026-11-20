/// Layer 2. Figma collection `Kezin — Behavior`, `state/*` and
/// `overlay/scrim`, as opacities from 0 to 1.
abstract final class KezinState {
  static const double hover = 0.08;
  static const double focus = 0.10;
  static const double pressed = 0.10;
  static const double dragged = 0.16;
  static const double disabledContent = 0.38;
  static const double disabledContainer = 0.12;

  /// Full opacity: content that is not dimmed.
  static const double opaque = 1;
  static const double overlayScrim = 0.32;

  /// `Shared/Banner` `Background Tint`: `Brand` at this opacity.
  static const double tint = 0.08;

  /// `Icon Badge` `Tint` of the Alert overlays: the tone colour at this
  /// opacity.
  static const double badgeTint = 0.12;
}
