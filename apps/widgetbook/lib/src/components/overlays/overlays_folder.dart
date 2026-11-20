import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/overlays/overlay_launcher.dart';
import 'package:kezin_widgetbook/src/components/overlays/picker_use_cases.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Components → Overlays`: menu, popover and tooltip of page
/// `01 — Base · Shared` / `02 — Base · Desktop`, the bottom sheet and
/// permission dialog of `03 — Base · Mobile`, the dialog and drawer of
/// `02 — Base · Desktop`, the adaptive alert, and the pickers and image
/// viewers of `PickerUseCases`, one use case per Figma
/// variant. Overlays open from a button in the stage. Sample texts are
/// catalogue content, not app text.
abstract final class OverlaysFolder {
  static const String name = 'Overlays';

  /// Families in the order of `component-catalog.md`.
  static const List<String> families = [
    'Menu',
    'Popover',
    'Tooltip',
    'BottomSheet',
    'PermissionDialog',
    'Dialog',
    'Drawer',
    'Alert',
    ...PickerUseCases.families,
  ];

  static const String open = 'Открыть';
  static const String menuTitle = 'Действия';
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
  static const String permissionTitle = 'Разрешить Kezin доступ к камере?';
  static const String permissionText =
      'Камера нужна, чтобы отсканировать QR встречи.';
  static const String allow = 'Разрешить';
  static const String edit = 'Изменить';
  static const String share = 'Поделиться';
  static const String showArrowKnob = 'Show Arrow';
  static const String textKnob = 'Text';
  static const String notNow = 'Не сейчас';

  /// Sample menu rows: two actions and a separated destructive one.
  static List<KezinMenuItem> menuItems({bool selection = false}) => [
    KezinMenuItem(
      label: edit,
      icon: KezinIcons.pencil,
      selected: selection,
      onSelected: () {},
    ),
    KezinMenuItem(
      label: share,
      icon: KezinIcons.openInNew,
      onSelected: () {},
    ),
    KezinMenuItem(
      label: destructive,
      icon: KezinIcons.trash,
      destructive: true,
      separated: true,
      onSelected: () {},
    ),
  ];

  /// Figma `Type` of `Shared/Menu`.
  /// Named `Type …` so the use cases do not repeat the folder name
  /// `Actions` in the navigation tree.
  static const Map<String, KezinMenuType> menuVariants = {
    'Type Actions': KezinMenuType.actions,
    'Type Selection': KezinMenuType.selection,
    'Type Sheet': KezinMenuType.sheet,
  };

  /// Figma `Placement` of `Shared/Popover`.
  static const Map<String, KezinPopoverPlacement> popoverVariants = {
    'Top': KezinPopoverPlacement.top,
    'Bottom': KezinPopoverPlacement.bottom,
    'Start': KezinPopoverPlacement.start,
    'End': KezinPopoverPlacement.end,
  };

  /// Figma `Size` × `Type` × `Tone` of `Mobile/BottomSheet`.
  static const Map<
    String,
    (KezinBottomSheetSize, KezinBottomSheetType, KezinOverlayTone)
  >
  bottomSheetVariants = {
    'Medium Sheet': (
      KezinBottomSheetSize.medium,
      KezinBottomSheetType.sheet,
      KezinOverlayTone.info,
    ),
    'Expanded Sheet': (
      KezinBottomSheetSize.expanded,
      KezinBottomSheetType.sheet,
      KezinOverlayTone.info,
    ),
    'Alert Info': (
      KezinBottomSheetSize.medium,
      KezinBottomSheetType.alert,
      KezinOverlayTone.info,
    ),
    'Alert Success': (
      KezinBottomSheetSize.medium,
      KezinBottomSheetType.alert,
      KezinOverlayTone.success,
    ),
    'Alert Warning': (
      KezinBottomSheetSize.medium,
      KezinBottomSheetType.alert,
      KezinOverlayTone.warning,
    ),
    'Alert Error': (
      KezinBottomSheetSize.medium,
      KezinBottomSheetType.alert,
      KezinOverlayTone.error,
    ),
  };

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

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      WidgetbookComponent(
        name: 'Menu',
        useCases: [
          for (final MapEntry(key: variant, value: type)
              in menuVariants.entries)
            WidgetbookUseCase(
              name: variant,
              builder: (context) => ActionStage(
                width: KezinSize.referenceWidthMobile,
                child: type == KezinMenuType.sheet
                    ? KezinMenu(
                        type: type,
                        items: menuItems(),
                      )
                    // The desktop menu sits in a popover surface.
                    : KezinPopover(
                        padded: false,
                        child: KezinMenu(
                          type: type,
                          title: menuTitle,
                          items: menuItems(
                            selection: type == KezinMenuType.selection,
                          ),
                        ),
                      ),
              ),
            ),
          WidgetbookUseCase(
            name: 'Adaptive',
            builder: (context) => OverlayLauncher(
              label: open,
              onOpen: (anchor) =>
                  KezinMenu.show(anchor, title: menuTitle, items: menuItems()),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Popover',
        useCases: [
          for (final MapEntry(key: variant, value: placement)
              in popoverVariants.entries)
            WidgetbookUseCase(
              name: variant,
              builder: (context) {
                // Knobs are read while building the use case.
                final showArrow = context.knobs.boolean(
                  label: showArrowKnob,
                  initialValue: true,
                );
                return OverlayLauncher(
                  label: open,
                  onOpen: (anchor) => KezinPopover.show<void>(
                    anchor,
                    title: title,
                    placement: placement,
                    showArrow: showArrow,
                    builder: (_) => const Text(text),
                  ),
                );
              },
            ),
        ],
      ),
      WidgetbookComponent(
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
      ),
      WidgetbookComponent(
        name: 'BottomSheet',
        useCases: [
          for (final MapEntry(key: variant, value: (size, type, tone))
              in bottomSheetVariants.entries)
            WidgetbookUseCase(
              name: variant,
              builder: (context) => OverlayLauncher(
                label: open,
                onOpen: (anchor) => KezinBottomSheet.show<bool>(
                  anchor,
                  builder: (_) => KezinBottomSheet<bool>(
                    size: size,
                    type: type,
                    tone: tone,
                    title: type == KezinBottomSheetType.alert
                        ? alertTitle
                        : title,
                    content: type == KezinBottomSheetType.alert
                        ? alertText
                        : text,
                    primaryAction: const KezinOverlayAction(
                      label: primary,
                      value: true,
                    ),
                    secondaryAction: const KezinOverlayAction(
                      label: secondary,
                      value: false,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      WidgetbookComponent(
        name: 'PermissionDialog',
        useCases: [
          WidgetbookUseCase(
            name: 'PermissionDialog',
            builder: (context) => OverlayLauncher(
              label: open,
              onOpen: (anchor) => KezinPermissionDialog.show(
                anchor,
                icon: KezinIcons.camera,
                title: permissionTitle,
                description: permissionText,
                allowLabel: allow,
                notNowLabel: notNow,
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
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
                    description: type == KezinDialogType.alert
                        ? alertText
                        : null,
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
      ),
      WidgetbookComponent(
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
      ),
      WidgetbookComponent(
        name: 'Alert',
        useCases: [
          WidgetbookUseCase(
            name: 'Adaptive',
            builder: (context) => OverlayLauncher(
              label: open,
              onOpen: (anchor) => KezinAlert.show<bool>(
                anchor,
                title: alertTitle,
                description: alertText,
                tone: KezinOverlayTone.error,
                primaryAction: const KezinOverlayAction(
                  label: destructive,
                  value: true,
                  destructive: true,
                ),
                secondaryAction: const KezinOverlayAction(
                  label: secondary,
                  value: false,
                ),
              ),
            ),
          ),
        ],
      ),
      ...PickerUseCases.components(),
    ],
  );
}
