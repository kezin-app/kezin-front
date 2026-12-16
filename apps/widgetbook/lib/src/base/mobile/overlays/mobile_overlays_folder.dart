import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:kezin_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Overlays`: `Mobile/BottomSheet` and
/// `Mobile/PermissionDialog` of page `03 — Base · Mobile`, one use case per
/// Figma variant; each opens from a button in the stage. Sample texts are
/// catalogue content, not app text.
abstract final class MobileOverlaysFolder {
  static const String name = 'Overlays';

  /// Families in catalogue order.
  static const List<String> families = [
    'BottomSheet',
    'PermissionDialog',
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

  static const String secondary = 'Отмена';

  static const String permissionTitle = 'Разрешить Example доступ к камере?';

  static const String permissionText =
      'Камера нужна, чтобы отсканировать QR встречи.';

  static const String allow = 'Разрешить';

  static const String notNow = 'Не сейчас';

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

  static List<WidgetbookComponent> components() => [
    _bottomSheet(),
    _permissionDialog(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _bottomSheet() => WidgetbookComponent(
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
                title: type == KezinBottomSheetType.alert ? alertTitle : title,
                content: type == KezinBottomSheetType.alert ? alertText : text,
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
  );

  static WidgetbookComponent _permissionDialog() => WidgetbookComponent(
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
  );
}
