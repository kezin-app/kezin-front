import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:widgetbook/widgetbook.dart';

/// The filters, location pickers and QR scanner of pages `04 — Product ·
/// Shared`, `05 — Product · Desktop` and `06 — Product · Mobile` in
/// `Components → Product` (story 15d), one use case per Figma variant.
/// Sample texts are catalogue content in the Figma copy (BRQ copy where the
/// BRQ wins), not app text.
abstract final class ProductFiltersPickers {
  static const List<String> families = [
    'EventFilterContent',
    'MobileFilterPanel',
    'DesktopFilterPanel',
    'UserFilterContent',
    'MobileLocationPicker',
    'DesktopLocationPicker',
    'QRScanner',
  ];

  /// Mobile: the Figma 440 frame, its 408 content and the narrowest 320.
  static const List<double> mobileWidths = [440, 408, 320];

  /// Desktop filter panel: Figma 520 and a narrow 400.
  static const List<double> panelWidths = [520, 400];

  /// Desktop picker: Figma 960 and 600, where the search column and the
  /// map stack (below 664 of content).
  static const List<double> pickerWidths = [960, 600];

  /// Stage height of the panels, pickers and scanner (Figma 720 / 640).
  static const double panelHeight = 720;
  static const double scannerHeight = 640;

  static const String filtersTitle = 'Фильтры';
  static const String filtersSubtitle = '5 групп · прокрутите список';
  static const String reset = 'Сбросить';

  /// BRQ-03 S3 step 2: the live count on Apply.
  static const String showEvents = 'Показать 12 встреч';
  static const String apply = 'Применить';

  static const String cityTitle = 'Город';
  static const String interestsTitle = 'Интересы';
  static const String dateTitle = 'Когда';
  static const String languageTitle = 'Язык встречи';
  static const String languageHelper = 'Можно выбрать несколько';
  static const String seatsTitle = 'Места';
  static const String seatsLabel = 'Только встречи, где есть места';
  static const String seatsDescription = 'Скроем встречи без свободных мест';
  static const String statusTitle = 'Статус участника';

  /// Catalogue samples. hardcoded-ui-text: allow
  static const List<KezinFilterOption> cities = [
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'almaty', label: 'Алматы'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'astana', label: 'Астана'),
  ];
  static const List<KezinFilterOption> interests = [
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'run', label: 'Бег'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'hike', label: 'Походы'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'board', label: 'Настолки'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'yoga', label: 'Йога'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'photo', label: 'Фото'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'other', label: 'Другое'),
  ];
  static const List<KezinFilterOption> dates = [
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'today', label: 'Сегодня'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'tomorrow', label: 'Завтра'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'weekend', label: 'Выходные'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'range', label: 'Свои даты'),
  ];
  static const List<KezinFilterOption> languages = [
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'kk', label: 'Қазақша'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'ru', label: 'Русский'),
    // hardcoded-ui-text: allow
    KezinFilterOption(id: 'en', label: 'English'),
  ];

  /// Figma `Status` of `Product/Desktop/FilterPanel` → option.
  static const Map<String, KezinFilterOption> statuses = {
    // hardcoded-ui-text: allow
    'All': KezinFilterOption(id: 'all', label: 'Все статусы'),
    // hardcoded-ui-text: allow
    'Active': KezinFilterOption(id: 'active', label: 'Активные'),
    // hardcoded-ui-text: allow
    'Blocked': KezinFilterOption(id: 'blocked', label: 'Заблокированные'),
  };

  static const String pickerTitle = 'Выбрать место';
  static const String visit = 'Место активности';
  static const String meet = 'Точка сбора';
  static const String searchLabel = 'Название или адрес';
  static const String searchPlaceholder = 'Найти место';
  static const String cancel = 'Отмена';

  /// BRQ-04 S7 step 4 «Choose this place».
  static const String choose = 'Выбрать это место';
  static const String selectedLabel = 'Выбранное место';
  static const String visitPlace = 'Көк-Жайлау';
  static const String meetPlace = 'Парковка у Медеу';
  static const String address = 'Алматы, Казахстан';
  static const List<String> visitResults = [
    'Медеу',
    'Иле-Алатауский парк',
    'Парк Первого Президента',
  ];
  static const List<String> meetResults = [
    'Парковка у Медеу',
    'Центральный вход Медеу',
    'Остановка «Медеу»',
  ];

  /// Typed-query matches in the search overlay (addresses), unlike the
  /// browsing list of catalog places under the field.
  static const List<String> addressMatches = [
    'ул. Горная, 548',
    'пр. Достык, 104',
  ];
  static const String meetLine = 'Сбор: парковка у Медеу';
  static const String visitLine = 'Активность: Көк-Жайлау';

  /// BRQ-04 A21: the catalog failed; the address search stays.
  static const String errorTitle = 'Не удалось загрузить места';
  static const String errorMessage =
      'Нет соединения с интернетом. Введите адрес в поле поиска.';
  static const String retry = 'Повторить';

  static const String scanHint = 'Наведите камеру на QR-код автора встречи';
  static const String checkHint = 'Отмечаем участие…';

  static List<WidgetbookComponent> components() => [
    _eventFilterContent(),
    _mobileFilterPanel(),
    _desktopFilterPanel(),
    _userFilterContent(),
    _locationPicker(desktop: false),
    _locationPicker(desktop: true),
    _qrScanner(),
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

  static WidgetbookComponent _eventFilterContent() => WidgetbookComponent(
    name: 'EventFilterContent',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, mobileWidths),
          child: const _EventFilterHost(),
        ),
      ),
    ],
  );

  static WidgetbookComponent _mobileFilterPanel() => WidgetbookComponent(
    name: 'MobileFilterPanel',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, mobileWidths),
          child: SizedBox(
            height: panelHeight,
            child: KezinMobileFilterPanel(
              title: filtersTitle,
              subtitle: filtersSubtitle,
              content: const _EventFilterHost(),
              resetLabel: reset,
              onReset: () {},
              applyLabel: showEvents,
              onApply: () {},
              onClose: () {},
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _desktopFilterPanel() => WidgetbookComponent(
    name: 'DesktopFilterPanel',
    useCases: [
      for (final MapEntry(key: name, value: status) in statuses.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: _width(context, panelWidths),
            child: SizedBox(
              height: panelHeight,
              child: KezinDesktopFilterPanel(
                title: filtersTitle,
                content: _StatusFilterHost(
                  key: ValueKey(name),
                  initial: status.id,
                ),
                resetLabel: reset,
                onReset: () {},
                applyLabel: apply,
                onApply: () {},
                onClose: () {},
              ),
            ),
          ),
        ),
      WidgetbookUseCase(
        name: 'Event filters',
        builder: (context) => ActionStage(
          width: _width(context, panelWidths),
          child: SizedBox(
            height: panelHeight,
            child: KezinDesktopFilterPanel(
              title: filtersTitle,
              subtitle: filtersSubtitle,
              content: const _EventFilterHost(),
              resetLabel: reset,
              onReset: () {},
              applyLabel: showEvents,
              onApply: () {},
              onClose: () {},
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _userFilterContent() => WidgetbookComponent(
    name: 'UserFilterContent',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, panelWidths),
          child: const _StatusFilterHost(initial: 'all'),
        ),
      ),
    ],
  );

  static WidgetbookComponent _locationPicker({required bool desktop}) =>
      WidgetbookComponent(
        name: desktop ? 'DesktopLocationPicker' : 'MobileLocationPicker',
        useCases: [
          for (final target in KezinLocationPickerTarget.values)
            for (final status in KezinLocationPickerStatus.values)
              WidgetbookUseCase(
                name: '${_variant(target)} ${_variant(status)}',
                builder: (context) => ActionStage(
                  width: _width(context, desktop ? pickerWidths : mobileWidths),
                  child: SizedBox(
                    height: panelHeight,
                    child: _PickerHost(
                      key: ValueKey('$desktop $target $status'),
                      desktop: desktop,
                      target: target,
                      status: status,
                    ),
                  ),
                ),
              ),
        ],
      );

  static WidgetbookComponent _qrScanner() => WidgetbookComponent(
    name: 'QRScanner',
    useCases: [
      for (final state in KezinQrScannerState.values)
        WidgetbookUseCase(
          name: _variant(state),
          builder: (context) => ActionStage(
            width: _width(context, mobileWidths),
            child: SizedBox(
              height: scannerHeight,
              child: KezinQrScannerFrame(
                state: state,
                hint: state == KezinQrScannerState.scanning
                    ? scanHint
                    : checkHint,
              ),
            ),
          ),
        ),
    ],
  );
}

/// Holds the event filter values so taps change them.
class _EventFilterHost extends StatefulWidget {
  const _EventFilterHost();

  @override
  State<_EventFilterHost> createState() => _EventFilterHostState();
}

class _EventFilterHostState extends State<_EventFilterHost> {
  String? _city = 'almaty';
  final Set<String> _interests = {'hike'};
  String? _date = 'today';
  final Set<String> _languages = {'ru'};
  bool _seats = false;

  void _toggle(Set<String> set, String id, bool selected) => setState(
    () => selected ? set.add(id) : set.remove(id),
  );

  @override
  Widget build(BuildContext context) => KezinEventFilterContent(
    cityTitle: ProductFiltersPickers.cityTitle,
    cityOptions: ProductFiltersPickers.cities,
    selectedCityId: _city,
    onCityChanged: (id) => setState(() => _city = id),
    interestsTitle: ProductFiltersPickers.interestsTitle,
    interestOptions: ProductFiltersPickers.interests,
    selectedInterestIds: _interests,
    onInterestChanged: (id, selected) => _toggle(_interests, id, selected),
    dateTitle: ProductFiltersPickers.dateTitle,
    dateOptions: ProductFiltersPickers.dates,
    selectedDateId: _date,
    onDateChanged: (id) => setState(() => _date = id),
    // The screen opens `KezinDateRangePicker` here; the catalogue selects
    // the option directly.
    customDateId: 'range',
    onCustomDateTap: () => setState(() => _date = 'range'),
    languageTitle: ProductFiltersPickers.languageTitle,
    languageHelper: ProductFiltersPickers.languageHelper,
    languageOptions: ProductFiltersPickers.languages,
    selectedLanguageIds: _languages,
    onLanguageChanged: (id, selected) => _toggle(_languages, id, selected),
    freeSeatsTitle: ProductFiltersPickers.seatsTitle,
    freeSeatsLabel: ProductFiltersPickers.seatsLabel,
    freeSeatsDescription: ProductFiltersPickers.seatsDescription,
    freeSeatsOnly: _seats,
    onFreeSeatsChanged: (value) => setState(() => _seats = value),
  );
}

/// Holds the admin status so taps change it, starting from [initial].
class _StatusFilterHost extends StatefulWidget {
  const _StatusFilterHost({required this.initial, super.key});

  final String initial;

  @override
  State<_StatusFilterHost> createState() => _StatusFilterHostState();
}

class _StatusFilterHostState extends State<_StatusFilterHost> {
  late String _status = widget.initial;

  @override
  Widget build(BuildContext context) => KezinAdminUserFilterContent(
    statusTitle: ProductFiltersPickers.statusTitle,
    statusOptions: ProductFiltersPickers.statuses.values.toList(),
    selectedStatusId: _status,
    onStatusChanged: (id) => setState(() => _status = id),
  );
}

/// A location picker in its Figma variant; the target chips switch the
/// target and a result tap selects the place.
class _PickerHost extends StatefulWidget {
  const _PickerHost({
    required this.desktop,
    required this.target,
    required this.status,
    super.key,
  });

  final bool desktop;
  final KezinLocationPickerTarget target;
  final KezinLocationPickerStatus status;

  @override
  State<_PickerHost> createState() => _PickerHostState();
}

class _PickerHostState extends State<_PickerHost> {
  late KezinLocationPickerTarget _target = widget.target;
  late KezinLocationPickerStatus _status = widget.status;
  late String? _place = widget.status == KezinLocationPickerStatus.selected
      ? _defaultPlace
      : null;

  String get _defaultPlace => _target == KezinLocationPickerTarget.visit
      ? ProductFiltersPickers.visitPlace
      : ProductFiltersPickers.meetPlace;

  void _select(String place) => setState(() {
    _place = place;
    _status = KezinLocationPickerStatus.selected;
  });

  void _reset() => setState(() {
    _place = null;
    _status = KezinLocationPickerStatus.search;
  });

  @override
  Widget build(BuildContext context) {
    final visit = _target == KezinLocationPickerTarget.visit;
    final place = _place;
    final search = KezinCombobox<String>(
      label: ProductFiltersPickers.searchLabel,
      placeholder: ProductFiltersPickers.searchPlaceholder,
      options: [
        for (final address in ProductFiltersPickers.addressMatches)
          KezinSelectOption(value: address, label: address),
      ],
      value: place,
      valueLabel: place,
      onChanged: (value) => value == null ? _reset() : _select(value),
    );
    final results = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final result
            in visit
                ? ProductFiltersPickers.visitResults
                : ProductFiltersPickers.meetResults)
          KezinSettingsRow(title: result, onTap: () => _select(result)),
      ],
    );
    const map = KezinMapPreview(
      target: KezinMapTarget.both,
      meetLabel: ProductFiltersPickers.meetLine,
      visitLabel: ProductFiltersPickers.visitLine,
    );
    final error = _status == KezinLocationPickerStatus.error;
    void onTargetChanged(KezinLocationPickerTarget target) => setState(() {
      _target = target;
      _place = null;
      if (!error) _status = KezinLocationPickerStatus.search;
    });
    return widget.desktop
        ? KezinDesktopLocationPicker(
            title: ProductFiltersPickers.pickerTitle,
            target: _target,
            status: _status,
            search: search,
            cancelLabel: ProductFiltersPickers.cancel,
            onCancel: _reset,
            confirmLabel: ProductFiltersPickers.choose,
            onConfirm: () {},
            visitLabel: ProductFiltersPickers.visit,
            meetLabel: ProductFiltersPickers.meet,
            onTargetChanged: onTargetChanged,
            results: results,
            selectedLabel: ProductFiltersPickers.selectedLabel,
            selectedName: place,
            selectedAddress: ProductFiltersPickers.address,
            map: map,
            errorTitle: ProductFiltersPickers.errorTitle,
            errorMessage: ProductFiltersPickers.errorMessage,
            retryLabel: ProductFiltersPickers.retry,
            onRetry: _reset,
          )
        : KezinMobileLocationPicker(
            title: ProductFiltersPickers.pickerTitle,
            target: _target,
            status: _status,
            search: search,
            cancelLabel: ProductFiltersPickers.cancel,
            onCancel: _reset,
            confirmLabel: ProductFiltersPickers.choose,
            onConfirm: () {},
            visitLabel: ProductFiltersPickers.visit,
            meetLabel: ProductFiltersPickers.meet,
            onTargetChanged: onTargetChanged,
            results: results,
            selectedLabel: ProductFiltersPickers.selectedLabel,
            selectedName: place,
            selectedAddress: ProductFiltersPickers.address,
            map: map,
            errorTitle: ProductFiltersPickers.errorTitle,
            errorMessage: ProductFiltersPickers.errorMessage,
            retryLabel: ProductFiltersPickers.retry,
            onRetry: _reset,
          );
  }
}
