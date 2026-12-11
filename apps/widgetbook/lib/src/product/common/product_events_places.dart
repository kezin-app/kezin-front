import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Common / Events` and `Places`: EventCard,
/// AttendanceConfirmation, QRCode, LocationCard and MapPreview of page
/// `04 — Product · Shared` (story 14b), one use case per Figma variant.
/// Sample texts are catalogue content in the Figma copy (register «вы»),
/// not app text.
abstract final class ProductEventsPlaces {
  static const List<String> families = [...eventsFamilies, ...placesFamilies];

  /// `Product / Common / Events` (with `ProductFolder.eventsFamilies`).
  static const List<String> eventsFamilies = [
    'EventCard',
    'AttendanceConfirmation',
    'QRCode',
  ];

  /// `Product / Common / Places`.
  static const List<String> placesFamilies = ['LocationCard', 'MapPreview'];

  /// Cards: Figma 358 and the narrowest 320.
  static const List<double> cardWidths = [358, 320];

  /// QRCode: Figma 408 and the narrowest 320.
  static const List<double> codeWidths = [408, 320];

  /// LocationCard: Figma 320, a picker row 408 and the feed tile 176.
  static const List<double> placeWidths = [
    320,
    408,
    KezinSize.locationCardTileWidth,
  ];

  /// MapPreview: Figma 560 and the narrowest 320.
  static const List<double> mapWidths = [560, 320];

  static const String eventTitle = 'На Көк-Жайлау вместе';
  static const String eventDate = '7 ноября · 08:00';
  static const String eventLocation = 'Алматы · Сбор у Медеу';
  static const String eventParticipants = '8 из 12 участников';
  static const String eventCategory = 'Походы';
  static const String eventRestriction = 'Только для женщин';
  static const String organizer = 'Айдана К.';
  static const String organizerStats = '24 встречи · явка 80 %';
  static const String commercial = 'Коммерческая';
  static const String coverAlt = 'Горное озеро';

  /// Figma `Status` (and the BRQ-05 join states) → the stub label.
  static String eventStatusLabel(KezinEventCardStatus status) =>
      switch (status) {
        KezinEventCardStatus.available => 'Осталось 4 места',
        KezinEventCardStatus.joined => 'Вы идёте',
        KezinEventCardStatus.requested => 'Заявка отправлена',
        KezinEventCardStatus.waitlisted => 'Лист ожидания: 2',
        KezinEventCardStatus.full => 'Лист ожидания',
        KezinEventCardStatus.cancelled => 'Встреча отменена',
      };

  /// Figma `Status` → (title, body, action).
  static (String, String, String) attendanceCopy(
    KezinAttendanceStatus status,
  ) => switch (status) {
    KezinAttendanceStatus.pending => (
      'Встреча через 60 минут',
      'Подтвердите участие, чтобы организатор знал, кого ждать.',
      'Да, я иду',
    ),
    KezinAttendanceStatus.confirmed => (
      'Вы идёте на встречу',
      'Организатор получил подтверждение. До встречи у Медеу!',
      'Открыть встречу',
    ),
    KezinAttendanceStatus.expired => (
      'Время ответа истекло',
      'Подтвердить участие уже нельзя.',
      'Открыть встречу',
    ),
  };
  static const String attendanceDeadline = 'Ответить до 08:00';
  static const String attendanceLeave = 'Не смогу прийти';

  /// A sample opaque check-in token.
  static const String qrToken = 'kz1.ev_8f3a2c.3b9d71e04c';

  static const String placeTitle = 'Парк Первого Президента';
  static const String placeKind = 'Природа · парк';
  static const String placeAddress = 'Бостандыкский · пр. Аль-Фараби';
  static const String placeHours = 'Открыто круглосуточно · по данным на 12.11';
  static const String placeDescription = 'Аллеи, фонтаны и вид на горы.';
  static const String placeActivity = '8 ближайших встреч';

  static const String meetLabel = 'Сбор: парковка у Медеу';
  static const String visitLabel = 'Активность: Көк-Жайлау';
  static const String route = 'Маршрут';

  static List<WidgetbookComponent> components() => [
    _eventCard(),
    _attendanceConfirmation(),
    _qrCode(),
    _locationCard(),
    _mapPreview(),
  ];

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static String _variant(Enum value) =>
      value.name[0].toUpperCase() + value.name.substring(1);

  static bool _flag(BuildContext context, String label, {bool on = true}) =>
      context.knobs.boolean(label: label, initialValue: on);

  static WidgetbookComponent _eventCard() => WidgetbookComponent(
    name: 'EventCard',
    useCases: [
      for (final status in KezinEventCardStatus.values)
        WidgetbookUseCase(
          name: _variant(status),
          builder: (context) {
            // Widgetbook knob names. hardcoded-ui-text: allow
            final photo = _flag(context, 'Cover Photo', on: false);
            // hardcoded-ui-text: allow
            final category = _flag(context, 'Show Category');
            // hardcoded-ui-text: allow
            final restriction = _flag(context, 'Show Restriction');
            // hardcoded-ui-text: allow
            final organizerShown = _flag(context, 'Show Organizer');
            // hardcoded-ui-text: allow
            final showCommercial = _flag(context, 'Show Commercial');
            // hardcoded-ui-text: allow
            final guest = _flag(context, 'Guest', on: false);
            // hardcoded-ui-text: allow
            final avatar = _flag(context, 'Organizer Avatar', on: false);
            return ActionStage(
              width: _width(context, cardWidths),
              child: SelectionValueHost<bool>(
                key: ValueKey(status),
                initialValue: false,
                builder: (context, saved, onSaved) => KezinEventCard(
                  title: context.knobs.string(
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    label: 'Title',
                    initialValue: eventTitle,
                  ),
                  dateTime: eventDate,
                  day: '7',
                  month: 'нояб',
                  weekday: 'сб',
                  status: status,
                  statusLabel: eventStatusLabel(status),
                  cover: photo ? DataDisplayKnobs.photo : null,
                  coverAlt: coverAlt,
                  categoryLabel: category ? eventCategory : null,
                  restrictionLabel: restriction ? eventRestriction : null,
                  location: eventLocation,
                  participants: eventParticipants,
                  organizerName: organizerShown ? organizer : null,
                  organizerAvatar: avatar ? DataDisplayKnobs.photo : null,
                  organizerStats: organizerStats,
                  commercialLabel: showCommercial ? commercial : null,
                  onOrganizerTap: guest ? null : () {},
                  saved: saved,
                  onSaveChanged: onSaved,
                  onTap: () {},
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _attendanceConfirmation() => WidgetbookComponent(
    name: 'AttendanceConfirmation',
    useCases: [
      for (final status in KezinAttendanceStatus.values)
        WidgetbookUseCase(
          name: _variant(status),
          builder: (context) {
            final (title, body, action) = attendanceCopy(status);
            return ActionStage(
              width: _width(context, cardWidths),
              child: KezinAttendanceConfirmation(
                status: status,
                title: title,
                eventTitle: eventTitle,
                body: body,
                deadline: attendanceDeadline,
                primaryLabel: action,
                onPrimary: () {},
                secondaryLabel: attendanceLeave,
                onSecondary: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _qrCode() => WidgetbookComponent(
    name: 'QRCode',
    useCases: [
      for (final state in KezinQrCodeState.values)
        WidgetbookUseCase(
          name: _variant(state),
          builder: (context) => ActionStage(
            width: _width(context, codeWidths),
            child: KezinEventQrCode(
              data: context.knobs.string(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Data',
                initialValue: qrToken,
              ),
              state: state,
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _locationCard() => WidgetbookComponent(
    name: 'LocationCard',
    useCases: [
      for (final selected in [false, true])
        WidgetbookUseCase(
          name: selected ? 'Selected' : 'None',
          builder: (context) {
            // Widgetbook knob names. hardcoded-ui-text: allow
            final photo = _flag(context, 'Cover Photo', on: false);
            // hardcoded-ui-text: allow
            final address = _flag(context, 'Show Address', on: selected);
            // hardcoded-ui-text: allow
            final hours = _flag(context, 'Show Hours', on: selected);
            // hardcoded-ui-text: allow
            final description = _flag(
              context,
              'Show Description',
              on: selected,
            );
            // hardcoded-ui-text: allow
            final kind = _flag(context, 'Show Kind');
            return ActionStage(
              width: _width(context, placeWidths),
              child: KezinLocationCard(
                title: placeTitle,
                kindLabel: kind ? placeKind : null,
                activityLabel: placeActivity,
                cover: photo ? DataDisplayKnobs.photo : null,
                address: address ? placeAddress : null,
                hours: hours ? placeHours : null,
                description: description ? placeDescription : null,
                selected: selected,
                onTap: () {},
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _mapPreview() => WidgetbookComponent(
    name: 'MapPreview',
    useCases: [
      for (final target in KezinMapTarget.values)
        WidgetbookUseCase(
          name: _variant(target),
          builder: (context) {
            // Widgetbook knob name. hardcoded-ui-text: allow
            final map = _flag(context, 'Map available');
            // Route label without a callback hides the button.
            // hardcoded-ui-text: allow
            final routeCallback = _flag(context, 'Route callback');
            return ActionStage(
              width: _width(context, mapWidths),
              child: KezinMapPreview(
                target: target,
                map: map ? _SampleMap(target: target) : null,
                meetLabel: meetLabel,
                visitLabel: visitLabel,
                routeLabel: route,
                onRoute: routeCallback ? () {} : null,
                onAttributionTap: () {},
              ),
            );
          },
        ),
    ],
  );
}

/// Stands in for the feature's OpenStreetMap layer: the markers on an empty
/// area (the catalogue requests no tiles).
class _SampleMap extends StatelessWidget {
  const _SampleMap({required this.target});

  final KezinMapTarget target;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (target != KezinMapTarget.visit)
        const PositionedDirectional(
          start: KezinSpacing.spacing64,
          bottom: KezinSpacing.spacing64,
          child: KezinMapMarker(
            kind: KezinMapMarkerKind.meet,
            semanticLabel: ProductEventsPlaces.meetLabel,
          ),
        ),
      if (target != KezinMapTarget.meet)
        const PositionedDirectional(
          end: KezinSpacing.spacing64,
          top: KezinSpacing.spacing32,
          child: KezinMapMarker(
            kind: KezinMapMarkerKind.visit,
            semanticLabel: ProductEventsPlaces.visitLabel,
          ),
        ),
    ],
  );
}
