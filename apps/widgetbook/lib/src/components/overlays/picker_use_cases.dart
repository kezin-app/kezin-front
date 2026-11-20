import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/data_display/data_display_knobs.dart';
import 'package:kezin_widgetbook/src/components/data_display/pending_image.dart';
import 'package:kezin_widgetbook/src/components/overlays/overlay_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The pickers of page `01 — Base · Shared` and the image viewers of
/// pages `02` / `03` in `Components → Overlays`: each panel inline per
/// Figma variant, plus an `Adaptive` use case that opens it from a button
/// (bottom sheet in a narrow window, popover or dialog in a wide one).
/// Sample texts are catalogue content, not app text.
abstract final class PickerUseCases {
  static const List<String> families = [
    'DatePicker',
    'DateRangePicker',
    'TimePicker',
    'ImageViewer',
  ];

  static const String open = 'Открыть';
  static const String dateTitle = 'Выберите дату';
  static const String rangeTitle = 'Выберите период';
  static const String timeTitle = 'Выберите время';
  static const String done = 'Готово';
  static const String apply = 'Применить';
  static const String cancel = 'Отмена';
  static const String timezone = 'Время Алматы';
  static const String viewerTitle = 'Фотографии встречи';
  static const String caption = 'Встреча у фонтана, 18:30';

  /// The Figma sample month: today 30 October 2026.
  static final DateTime today = DateTime(2026, 10, 30);
  static final DateTime firstDate = DateTime(2026);
  static final DateTime lastDate = DateTime(2027, 12, 31);

  static const List<TimeOfDay> quickTimes = [
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 12, minute: 0),
    TimeOfDay(hour: 18, minute: 30),
    TimeOfDay(hour: 20, minute: 0),
  ];

  /// Figma `Layout` of `Shared/DateRangePicker`.
  static const Map<String, KezinDateRangePickerLayout> rangeVariants = {
    'Two Months': KezinDateRangePickerLayout.twoMonths,
    'One Month': KezinDateRangePickerLayout.oneMonth,
  };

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

  /// Weekends are disabled in the `Disabled Days` date picker.
  static bool weekday(DateTime day) =>
      day.weekday != DateTime.saturday && day.weekday != DateTime.sunday;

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

  static List<WidgetbookComponent> components() => [
    WidgetbookComponent(
      name: 'DatePicker',
      useCases: [
        WidgetbookUseCase(
          name: 'DatePicker',
          builder: (context) => ActionStage(
            width: KezinSize.datePickerWidth,
            child: KezinDatePicker(
              title: dateTitle,
              confirmLabel: done,
              firstDate: firstDate,
              lastDate: lastDate,
              currentDate: today,
              initialDate: DateTime(2026, 10, 31),
              onConfirm: (_) {},
            ),
          ),
        ),
        WidgetbookUseCase(
          name: 'Disabled Days',
          builder: (context) => ActionStage(
            width: KezinSize.datePickerWidth,
            child: KezinDatePicker(
              title: dateTitle,
              confirmLabel: done,
              firstDate: DateTime(2026, 10, 5),
              lastDate: DateTime(2026, 10, 28),
              currentDate: today,
              selectableDayPredicate: weekday,
              onConfirm: (_) {},
            ),
          ),
        ),
        WidgetbookUseCase(
          name: 'Adaptive',
          builder: (context) => OverlayLauncher(
            label: open,
            onOpen: (anchor) => KezinDatePicker.show(
              anchor,
              title: dateTitle,
              confirmLabel: done,
              firstDate: firstDate,
              lastDate: lastDate,
              currentDate: today,
            ),
          ),
        ),
      ],
    ),
    WidgetbookComponent(
      name: 'DateRangePicker',
      useCases: [
        for (final MapEntry(key: variant, value: layout)
            in rangeVariants.entries)
          WidgetbookUseCase(
            name: variant,
            builder: (context) => ActionStage(
              width: layout == KezinDateRangePickerLayout.twoMonths
                  ? KezinSize.dateRangePickerTwoMonthsWidth
                  : KezinSize.datePickerWidth,
              child: KezinDateRangePicker(
                title: rangeTitle,
                applyLabel: apply,
                cancelLabel: cancel,
                firstDate: firstDate,
                lastDate: lastDate,
                currentDate: today,
                layout: layout,
                initialRange: DateTimeRange(
                  start: DateTime(2026, 11, 12),
                  end: DateTime(2026, 11, 18),
                ),
                onApply: (_) {},
                onCancel: () {},
              ),
            ),
          ),
        WidgetbookUseCase(
          name: 'Adaptive',
          builder: (context) => OverlayLauncher(
            label: open,
            onOpen: (anchor) => KezinDateRangePicker.show(
              anchor,
              title: rangeTitle,
              applyLabel: apply,
              cancelLabel: cancel,
              firstDate: firstDate,
              lastDate: lastDate,
              currentDate: today,
            ),
          ),
        ),
      ],
    ),
    WidgetbookComponent(
      name: 'TimePicker',
      useCases: [
        WidgetbookUseCase(
          name: 'TimePicker',
          builder: (context) => ActionStage(
            width: KezinSize.timePickerWidth,
            child: KezinTimePicker(
              title: timeTitle,
              confirmLabel: done,
              initialTime: const TimeOfDay(hour: 18, minute: 30),
              quickTimes: quickTimes,
              timezoneLabel: timezone,
              onConfirm: (_) {},
            ),
          ),
        ),
        WidgetbookUseCase(
          name: 'No Quick Times',
          builder: (context) => ActionStage(
            width: KezinSize.timePickerWidth,
            child: KezinTimePicker(
              title: timeTitle,
              confirmLabel: done,
              initialTime: const TimeOfDay(hour: 18, minute: 30),
              onConfirm: (_) {},
            ),
          ),
        ),
        WidgetbookUseCase(
          name: 'Adaptive',
          builder: (context) => OverlayLauncher(
            label: open,
            onOpen: (anchor) => KezinTimePicker.show(
              anchor,
              title: timeTitle,
              confirmLabel: done,
              minuteStep: 5,
              quickTimes: quickTimes,
              timezoneLabel: timezone,
            ),
          ),
        ),
      ],
    ),
    WidgetbookComponent(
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
            ),
          ),
        ),
      ],
    ),
  ];
}
