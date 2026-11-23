/// Figma property `Input Mode` of the selection fields (Global Rules
/// 07.11.2026): `Editable` is the base set (`Shared/SelectField`,
/// `Shared/DateField`, …), `Picker` the `…/Picker` set.
enum KezinFieldInputMode {
  /// Keyboard entry with suggestions: a text field whose list or picker
  /// opens from the typed text or the trailing chevron.
  editable,

  /// Choice only, no keyboard entry: the picker row whose list or picker
  /// opens as an overlay (popover from 840 dp, bottom sheet below).
  picker,
}
