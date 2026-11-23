import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Desktop / Overlays`: `Desktop/Dialog`, `Desktop/Drawer` and
/// `Desktop/Tooltip` of page `02 — Base · Desktop`, one use case per Figma
/// variant; dialog and drawer open from a button in the stage. Sample texts
/// are catalogue content, not app text.
abstract final class DesktopOverlaysFolder {
  static const String name = 'Overlays';

  /// Families in catalogue order.
  static const List<String> families = [
    'Dialog',
    'Drawer',
    'Tooltip',
  ];

  static const String open = 'Открыть';

  static const String title = 'Управление встречей';

  static const String text =
      'Здесь можно разместить форму, подробности встречи или другую '
      'информацию.';

  static const String alertTitle = 'Удалить встречу?';

  static const String alertText =
      'Участники получат уведомление об отмене. Это действие нельзя отменить.';

  static const String primary = 'Подтвердить';

  static const String destructive = 'Удалить';

  static const String secondary = 'Отмена';

  static const String tooltip = 'Настройки профиля';

  static const String textKnob = 'Text';

  /// Figma `Type` × `Tone` × `Length` of `Desktop/Dialog`; the destructive
  /// Standard dialog is a destructive primary action.
  static const Map<
    String,
    (KezinDialogType, KezinOverlayTone, KezinDialogLength, bool)
  >
  dialogVariants = {
    'Standard': (
      KezinDialogType.standard,
      KezinOverlayTone.info,
      KezinDialogLength.short,
      false,
    ),
    'Standard Destructive': (
      KezinDialogType.standard,
      KezinOverlayTone.info,
      KezinDialogLength.short,
      true,
    ),
    'Standard Long': (
      KezinDialogType.standard,
      KezinOverlayTone.info,
      KezinDialogLength.long,
      false,
    ),
    'Alert Info': (
      KezinDialogType.alert,
      KezinOverlayTone.info,
      KezinDialogLength.short,
      false,
    ),
    'Alert Success': (
      KezinDialogType.alert,
      KezinOverlayTone.success,
      KezinDialogLength.short,
      false,
    ),
    'Alert Warning': (
      KezinDialogType.alert,
      KezinOverlayTone.warning,
      KezinDialogLength.short,
      false,
    ),
    'Alert Error': (
      KezinDialogType.alert,
      KezinOverlayTone.error,
      KezinDialogLength.short,
      true,
    ),
  };

  /// Figma `Status` of `Desktop/Drawer` (Error is a StateView in the
  /// content).
  static const Map<String, bool> drawerVariants = {
    'Loaded': false,
    'Loading': true,
  };

  static List<WidgetbookComponent> components() => [
    _dialog(),
    _drawer(),
    _tooltip(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _tooltip() => WidgetbookComponent(
    name: 'Tooltip',
    useCases: [
      WidgetbookUseCase(
        name: 'Tooltip',
        builder: (context) => ActionStage(
          width: KezinSize.referenceWidthMobile,
          child: KezinTooltip(
            message: context.knobs.string(
              label: textKnob,
              initialValue: tooltip,
            ),
            child: KezinIconButton(
              icon: KezinIcons.settings,
              semanticLabel: tooltip,
              type: KezinButtonType.text,
              onPressed: () {},
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _dialog() => WidgetbookComponent(
    name: 'Dialog',
    useCases: [
      for (final MapEntry(
            key: variant,
            value: (type, tone, length, isDestructive),
          )
          in dialogVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => OverlayLauncher(
            label: open,
            onOpen: (anchor) => KezinDialog.show<bool>(
              anchor,
              maxWidth: type == KezinDialogType.alert
                  ? KezinSize.dialogAlertMaxWidth
                  : KezinSize.dialogMaxWidth,
              builder: (_) => KezinDialog<bool>(
                type: type,
                tone: tone,
                length: length,
                title: type == KezinDialogType.alert ? alertTitle : title,
                description: type == KezinDialogType.alert ? alertText : null,
                primaryAction: KezinOverlayAction(
                  label: isDestructive ? destructive : primary,
                  value: true,
                  destructive: isDestructive,
                ),
                secondaryAction: const KezinOverlayAction(
                  label: secondary,
                  value: false,
                ),
                child: type == KezinDialogType.alert
                    ? null
                    : Text(
                        length == KezinDialogLength.long ? text * 30 : text,
                      ),
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _drawer() => WidgetbookComponent(
    name: 'Drawer',
    useCases: [
      for (final MapEntry(key: variant, value: loading)
          in drawerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => OverlayLauncher(
            label: open,
            onOpen: (anchor) => KezinDrawer.show<bool>(
              anchor,
              builder: (_) => KezinDrawer<bool>(
                title: title,
                loading: loading,
                primaryAction: const KezinOverlayAction(
                  label: primary,
                  value: true,
                ),
                secondaryAction: const KezinOverlayAction(
                  label: secondary,
                  value: false,
                ),
                child: const Text(text),
              ),
            ),
          ),
        ),
    ],
  );
}
