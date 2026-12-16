import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/data_display/pending_image.dart';
import 'package:kezin_widgetbook/src/base/common/overlays/overlay_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Overlays`: menu and popover of page
/// `01 — Base · Shared`, the adaptive alert, and the adaptive image viewer
/// (`Mobile/ImageViewer` / `Desktop/ImageViewer`), one use case per Figma
/// variant. Overlays open from a button in the stage. Sample texts are
/// catalogue content, not app text.
abstract final class OverlaysFolder {
  static const String name = 'Overlays';

  /// Families in catalogue order.
  static const List<String> families = [
    'Menu',
    'Popover',
    'Alert',
    'ImageViewer',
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

  static const String destructive = 'Удалить';

  static const String secondary = 'Отмена';

  static const String edit = 'Изменить';

  static const String share = 'Поделиться';

  static const String showArrowKnob = 'Show Arrow';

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

  static List<WidgetbookComponent> components() => [
    _menu(),
    _popover(),
    _alert(),
    _imageViewer(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _menu() => WidgetbookComponent(
    name: 'Menu',
    useCases: [
      for (final MapEntry(key: variant, value: type) in menuVariants.entries)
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
  );

  static WidgetbookComponent _popover() => WidgetbookComponent(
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
  );

  static WidgetbookComponent _alert() => WidgetbookComponent(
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
  );

  static const String viewerTitle = 'Фотографии встречи';

  static const String caption = 'Встреча у фонтана, 18:30';

  /// Figma families × `Status` of the image viewer, and whether it has a
  /// title.
  static const Map<String, (KezinImageViewerType, String, bool)>
  viewerVariants = {
    'Mobile Loaded': (KezinImageViewerType.mobile, 'loaded', true),
    'Mobile Loading': (KezinImageViewerType.mobile, 'loading', true),
    'Mobile Error': (KezinImageViewerType.mobile, 'error', true),
    'Mobile No Title': (KezinImageViewerType.mobile, 'loaded', false),
    'Desktop Loaded': (KezinImageViewerType.desktop, 'loaded', true),
    'Desktop Loading': (KezinImageViewerType.desktop, 'loading', true),
    'Desktop Error': (KezinImageViewerType.desktop, 'error', true),
  };

  static List<KezinGalleryImage> photos(String status) => [
    for (var i = 0; i < 4; i++)
      KezinGalleryImage(
        image: switch (status) {
          'loading' => const PendingImage(),
          'error' => DataDisplayKnobs.broken,
          _ => DataDisplayKnobs.photo,
        },
        alt: DataDisplayKnobs.imageAlt,
        caption: i == 0 ? caption : null,
      ),
  ];

  static WidgetbookComponent _imageViewer() => WidgetbookComponent(
    name: 'ImageViewer',
    useCases: [
      for (final MapEntry(key: variant, value: (type, status, titled))
          in viewerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => SizedBox(
            width: type == KezinImageViewerType.desktop
                ? KezinSize.imageViewerMaxWidth
                : KezinSize.referenceWidthMobile,
            height: KezinSize.referenceWidthMobile * 2,
            child: KezinImageViewer(
              title: titled ? viewerTitle : null,
              type: type,
              images: photos(status),
              errorIllustration: StatusIllustration.serverError,
              onClose: () {},
            ),
          ),
        ),
      WidgetbookUseCase(
        name: 'Adaptive',
        builder: (context) => OverlayLauncher(
          label: open,
          onOpen: (anchor) => KezinImageViewer.show(
            anchor,
            title: viewerTitle,
            images: photos('loaded'),
            errorIllustration: StatusIllustration.serverError,
          ),
        ),
      ),
    ],
  );
}
