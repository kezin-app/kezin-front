import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The knobs shared by the action use cases, read inside a use case
/// builder. Sample labels are catalogue content, not app text.
abstract final class ActionKnobs {
  static const String shortLabel = 'Продолжить';
  static const String menuLabel = 'Ещё действия';
  static const String longLabel =
      'Подтвердить участие во встрече и отправить уведомление организатору';

  /// Container widths: the narrowest phone, the mobile reference and the
  /// desktop reference.
  static const List<double> widths = [
    320,
    KezinSize.referenceWidthMobile,
    KezinSize.referenceWidthDesktop,
  ];

  static String label(BuildContext context) => context.knobs.object.segmented(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Label length',
    options: const [shortLabel, longLabel],
    labelBuilder: (value) => value == shortLabel ? 'Short' : 'Long',
  );

  static double width(BuildContext context) => context.knobs.object.segmented(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Container width',
    options: widths,
    initialOption: KezinSize.referenceWidthMobile,
    labelBuilder: (value) => value.toStringAsFixed(0),
  );

  /// Accessible name of the SplitButton menu part.
  static String menuSemanticLabel(BuildContext context) => context.knobs.string(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Menu label',
    initialValue: menuLabel,
  );

  static bool enabled(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Enabled', initialValue: true);

  static bool loading(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Loading');

  /// `KezinButton.expand`: fill the stage width.
  static bool expand(BuildContext context) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.boolean(label: 'Expand', initialValue: true);

  /// Figma `Tone`.
  static KezinActionTone tone(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Tone',
        options: KezinActionTone.values,
        labelBuilder: (value) => value.name,
      );

  /// Figma `Size` of `Shared/Button/*`.
  static KezinButtonSize size(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Size',
        options: KezinButtonSize.values,
        initialOption: KezinButtonSize.medium,
        labelBuilder: (value) => value.name,
      );

  /// An icon knob that may be off, for `Show Leading/Trailing Icon`.
  static KezinIcons? optionalIcon(BuildContext context, String label) =>
      context.knobs.objectOrNull.dropdown(
        label: label,
        options: KezinIcons.values,
        labelBuilder: (value) => value.name,
      );

  static KezinIcons icon(BuildContext context) => context.knobs.object.dropdown(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Icon',
    options: KezinIcons.values,
    labelBuilder: (value) => value.name,
  );

  static KezinSignInTitle signInTitle(BuildContext context) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Title',
        options: KezinSignInTitle.values,
        initialOption: KezinSignInTitle.continueWith,
        labelBuilder: (value) => value.name,
      );

  /// Callback that is null while the Enabled knob is off.
  static VoidCallback? onPressed(BuildContext context) =>
      enabled(context) ? () {} : null;
}
