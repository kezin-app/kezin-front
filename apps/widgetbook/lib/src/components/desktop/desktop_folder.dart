import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/components/actions/action_knobs.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/desktop/desktop_layout_use_cases.dart';
import 'package:kezin_widgetbook/src/components/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Components → Desktop`: the desktop components of page
/// `02 — Base · Desktop` (the scaffolds come from [DesktopLayoutUseCases]),
/// one use case per Figma variant, each in a stage
/// with a container-width knob (the Figma Regular 1152 and Compact 720
/// frames and the narrowest phone). Sample texts are catalogue content,
/// not app text.
abstract final class DesktopFolder {
  static const String name = 'Desktop';

  static const List<String> families = [
    'Table',
    'TableHeader',
    'Pagination',
    ...DesktopLayoutUseCases.families,
    'NavigationRail',
  ];

  /// Figma `Alignment` of `Desktop/NavigationRail`.
  static const Map<String, KezinNavigationRailAlignment> railVariants = {
    'Top': KezinNavigationRailAlignment.top,
    'Center': KezinNavigationRailAlignment.center,
  };
  static const List<String> railLabels = ['Лента', 'Планы', 'Чаты', 'Профиль'];
  static const List<(KezinIcons, KezinIcons)> railIcons = [
    (KezinIcons.feedOutline, KezinIcons.feedFilled),
    (KezinIcons.plansOutline, KezinIcons.plansFilled),
    (KezinIcons.chatsOutline, KezinIcons.chatsFilled),
    (KezinIcons.profileOutline, KezinIcons.profileFilled),
  ];
  static const String railFabLabel = 'Создать встречу';
  static const String railBadgeLabel = 'Есть новое';

  /// Stage widths: Figma Table Regular and Compact, and 320.
  static const List<double> widths = [1152, 720, 320];

  static const String title = 'Участники';
  static const String description = 'Просмотр и управление записями';
  static const String addLabel = 'Добавить';
  static const String exportLabel = 'Экспорт';
  static const String resetLabel = 'Сбросить фильтры';
  static const String filtersLabel = 'Фильтры';
  static const String searchLabel = 'Поиск';
  static const String searchField = 'Имя или e-mail';
  static const String dateFrom = 'Дата с';
  static const String dateTo = 'Дата по';
  static const String participantColumn = 'Участник';
  static const String statusColumn = 'Статус';
  static const String dateColumn = 'Дата';
  static const String cityColumn = 'Город';
  static const String actionsColumn = 'Действия';
  static const String moreLabel = 'Ещё действия';
  static const String activeStatus = 'Активен';
  static const String blockLabel = 'Заблокировать';
  static const String deleteLabel = 'Удалить';
  static const String emptyTitle = 'Пока нет участников';
  static const String emptyDescription =
      'Добавьте первого участника с помощью кнопки выше.';
  static const String errorTitle = 'Не удалось загрузить таблицу';
  static const String errorDescription =
      'Проверьте соединение и попробуйте ещё раз.';
  static const String retryLabel = 'Повторить';
  static const String pageSizeLabel = 'Строк на странице:';
  static const List<int> pageSizes = [4, 10, 25, 50, 100];
  static const int pageCount = 12;
  static const int recordCount = 48;

  /// Figma `Content` × `Selection` of `Desktop/Table`: (loading, error,
  /// empty, preselected).
  static const Map<String, (bool, bool, bool, bool)> tableVariants = {
    'Data': (false, false, false, false),
    'Selected': (false, false, false, true),
    'Loading': (true, false, false, false),
    'Empty': (false, false, true, false),
    'Error': (false, true, false, false),
  };

  /// Figma `Position` × `Async` of `Desktop/Pagination` (0-based page of
  /// 12).
  static const Map<String, (int, bool)> paginationVariants = {
    'First': (0, false),
    'Middle': (5, false),
    'Last': (11, false),
    'Loading': (5, true),
  };

  static const List<String> headerVariants = ['Regular', 'Compact'];

  static const List<String> _names = [
    'Айдана Н.',
    'Ерлан К.',
    'Мария С.',
    'Тимур А.',
  ];
  static const List<String> _cities = ['Алматы', 'Астана', 'Шымкент'];

  /// The sample rows of the table use cases.
  static final List<DesktopSampleRow> rows = [
    for (var i = 0; i < 4; i++)
      DesktopSampleRow(
        id: 'user_00${i + 1}',
        name: _names[i],
        city: _cities[i % _cities.length],
        date: '${30 - i}.10.2026',
      ),
  ];

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _table(),
      _tableHeader(),
      _pagination(),
      ...DesktopLayoutUseCases.components(),
      _navigationRail(),
    ],
  );

  static WidgetbookComponent _navigationRail() => WidgetbookComponent(
    name: 'NavigationRail',
    useCases: [
      for (final MapEntry(key: variant, value: alignment)
          in railVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final menu = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Menu',
              initialValue: true,
            );
            final fab = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show FAB',
              initialValue: true,
            );
            final fourth = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Item 4',
              initialValue: true,
            );
            return ActionStage(
              width: width(context),
              child: SizedBox(
                height: 800,
                child: SelectionValueHost<int>(
                  initialValue: 0,
                  builder: (context, value, onChanged) => KezinNavigationRail(
                    destinations: [
                      for (final (i, label)
                          in railLabels.take(fourth ? 4 : 3).indexed)
                        KezinNavigationDestination(
                          label: label,
                          icon: railIcons[i].$1,
                          selectedIcon: railIcons[i].$2,
                          badge: i == 2
                              ? const KezinBadge.dot(
                                  size: KezinBadgeSize.small,
                                  tone: KezinBadgeTone.error,
                                  semanticLabel: railBadgeLabel,
                                )
                              : null,
                        ),
                    ],
                    selectedIndex: value < (fourth ? 4 : 3) ? value : 0,
                    onSelected: onChanged,
                    alignment: alignment,
                    onMenuPressed: menu ? () {} : null,
                    fabLabel: fab ? railFabLabel : null,
                    onFabPressed: fab ? () {} : null,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static double width(BuildContext context) => context.knobs.object.segmented(
    // Widgetbook knob name. hardcoded-ui-text: allow
    label: 'Container width',
    options: widths,
    initialOption: widths.first,
    labelBuilder: (value) => value.toStringAsFixed(0),
  );

  static WidgetbookComponent _table() => WidgetbookComponent(
    name: 'Table',
    useCases: [
      for (final MapEntry(key: variant, value: (loading, error, empty, some))
          in tableVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: width(context),
            child: _TableDemo(
              loading: loading,
              error: error,
              empty: empty,
              preselected: some,
              showHeader: context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Show Header',
                initialValue: true,
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _tableHeader() => WidgetbookComponent(
    name: 'TableHeader',
    useCases: [
      for (final variant in headerVariants)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: variant == 'Regular' ? widths.first : widths[1],
            child: const _SampleHeader(),
          ),
        ),
    ],
  );

  static WidgetbookComponent _pagination() => WidgetbookComponent(
    name: 'Pagination',
    useCases: [
      for (final MapEntry(key: variant, value: (index, loading))
          in paginationVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final enabled = ActionKnobs.enabled(context);
            return ActionStage(
              width: width(context),
              child: _PaginationDemo(
                initialIndex: index,
                loading: loading,
                enabled: enabled,
              ),
            );
          },
        ),
    ],
  );

  /// Rows per page of the use cases (Figma 4 of 48 gives 12 pages).
  static const int defaultPageSize = 4;

  /// Pages of [recordCount] records at [size] rows per page.
  static int pagesFor(int size) {
    final pages = (recordCount / size).ceil();
    return pages < 1 ? 1 : pages;
  }

  /// «1–4 из 48» for page [index] of [size] rows; an index past the end
  /// shows the last records.
  static String range(int index, int size) {
    final first = (index * size + 1).clamp(1, recordCount);
    final last = ((index + 1) * size).clamp(first, recordCount);
    return '$first–$last из $recordCount';
  }

  /// The bulk-bar label «Выбрано: 2».
  static String selectedLabel(int count) => '$selectedPrefix$count';
  static const String selectedPrefix = 'Выбрано: ';
}

/// One sample row of the table use cases.
@immutable
class DesktopSampleRow {
  const DesktopSampleRow({
    required this.id,
    required this.name,
    required this.city,
    required this.date,
  });

  final String id;
  final String name;
  final String city;
  final String date;
}

/// The Figma table header: title, count, description, Add, search, the
/// date range and the filters button.
class _SampleHeader extends StatelessWidget {
  const _SampleHeader();

  @override
  Widget build(BuildContext context) => KezinTableHeader(
    title: DesktopFolder.title,
    description: DesktopFolder.description,
    recordCount: DesktopFolder.recordCount,
    actions: [
      KezinButton(
        label: DesktopFolder.exportLabel,
        type: KezinButtonType.outlined,
        onPressed: () {},
      ),
      KezinButton(
        label: DesktopFolder.addLabel,
        leadingIcon: KezinIcons.add,
        onPressed: () {},
      ),
    ],
    searchLabel: DesktopFolder.searchLabel,
    search: const KezinTextField(
      label: DesktopFolder.searchField,
      size: KezinTextFieldSize.compact,
    ),
    filters: const [
      KezinTextField(
        label: DesktopFolder.dateFrom,
        size: KezinTextFieldSize.compact,
      ),
      KezinTextField(
        label: DesktopFolder.dateTo,
        size: KezinTextFieldSize.compact,
      ),
    ],
    filtersAction: KezinButton(
      label: DesktopFolder.filtersLabel,
      type: KezinButtonType.outlined,
      leadingIcon: KezinIcons.filter,
      onPressed: () {},
    ),
  );
}

/// A table use case that owns its selection, sort order and page.
class _TableDemo extends StatefulWidget {
  const _TableDemo({
    required this.loading,
    required this.error,
    required this.empty,
    required this.preselected,
    required this.showHeader,
  });

  final bool loading;
  final bool error;
  final bool empty;
  final bool preselected;
  final bool showHeader;

  @override
  State<_TableDemo> createState() => _TableDemoState();
}

class _TableDemoState extends State<_TableDemo> {
  late Set<DesktopSampleRow> _selected = _initialSelection();
  bool _ascending = true;
  int _page = 0;

  Set<DesktopSampleRow> _initialSelection() =>
      widget.preselected ? {DesktopFolder.rows.first} : {};

  @override
  void didUpdateWidget(_TableDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preselected != widget.preselected) {
      _selected = _initialSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.empty
        ? const <DesktopSampleRow>[]
        : (DesktopFolder.rows.toList()..sort(
            (a, b) => _ascending
                ? a.name.compareTo(b.name)
                : b.name.compareTo(a.name),
          ));
    return KezinTable<DesktopSampleRow>(
      header: widget.showHeader ? const _SampleHeader() : null,
      rows: rows,
      loading: widget.loading,
      empty: const KezinTableMessage(
        title: DesktopFolder.emptyTitle,
        description: DesktopFolder.emptyDescription,
      ),
      error: widget.error
          ? KezinTableMessage(
              title: DesktopFolder.errorTitle,
              description: DesktopFolder.errorDescription,
              actionLabel: DesktopFolder.retryLabel,
              onAction: () {},
            )
          : null,
      selected: _selected,
      onSelectionChanged: (value) => setState(() => _selected = value),
      bulkLabel: DesktopFolder.selectedLabel(_selected.length),
      bulkActions: [
        KezinButton(
          label: DesktopFolder.blockLabel,
          type: KezinButtonType.outlined,
          size: KezinButtonSize.small,
          expand: false,
          onPressed: () {},
        ),
        KezinButton(
          label: DesktopFolder.deleteLabel,
          type: KezinButtonType.outlined,
          size: KezinButtonSize.small,
          tone: KezinActionTone.destructive,
          leadingIcon: KezinIcons.trash,
          expand: false,
          onPressed: () {},
        ),
      ],
      onRowTap: (_) {},
      sortColumnIndex: 0,
      sortAscending: _ascending,
      columns: [
        KezinTableColumn(
          label: DesktopFolder.participantColumn,
          width: 320,
          onSort: () => setState(() => _ascending = !_ascending),
          cellBuilder: (context, row) =>
              KezinTableCell.user(row.name, secondary: row.id),
        ),
        KezinTableColumn(
          label: DesktopFolder.statusColumn,
          width: 160,
          cellBuilder: (context, row) => const KezinTableCell.status(
            KezinStatusLabel(
              label: DesktopFolder.activeStatus,
              tone: KezinStatusTone.success,
            ),
          ),
        ),
        KezinTableColumn(
          label: DesktopFolder.dateColumn,
          cellBuilder: (context, row) => KezinTableCell.date(row.date),
        ),
        KezinTableColumn(
          label: DesktopFolder.cityColumn,
          width: 256,
          flex: 1,
          cellBuilder: (context, row) => KezinTableCell.text(row.city),
        ),
        KezinTableColumn(
          label: DesktopFolder.actionsColumn,
          width: 128,
          cellBuilder: (context, row) => KezinTableCell.actions([
            KezinIconButton(
              icon: KezinIcons.moreVert,
              semanticLabel: DesktopFolder.moreLabel,
              type: KezinButtonType.text,
              onPressed: () {},
            ),
          ]),
        ),
      ],
      pagination: KezinDesktopPagination(
        currentIndex: _page,
        pageCount: DesktopFolder.pageCount,
        onChanged: (value) => setState(() => _page = value),
        rangeLabel: DesktopFolder.range(_page, DesktopFolder.defaultPageSize),
        loading: widget.loading,
      ),
    );
  }
}

/// A desktop pagination use case that owns its page and page size; a new
/// size recomputes the page count and goes back to the first page.
class _PaginationDemo extends StatefulWidget {
  const _PaginationDemo({
    required this.initialIndex,
    required this.loading,
    required this.enabled,
  });

  final int initialIndex;
  final bool loading;
  final bool enabled;

  @override
  State<_PaginationDemo> createState() => _PaginationDemoState();
}

class _PaginationDemoState extends State<_PaginationDemo> {
  late int _index = widget.initialIndex;
  int _size = DesktopFolder.defaultPageSize;

  @override
  void didUpdateWidget(_PaginationDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _index = widget.initialIndex;
      _size = DesktopFolder.defaultPageSize;
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = DesktopFolder.pagesFor(_size);
    final index = _index.clamp(0, count - 1);
    return KezinDesktopPagination(
      currentIndex: index,
      pageCount: count,
      onChanged: (value) => setState(() => _index = value),
      rangeLabel: DesktopFolder.range(index, _size),
      pageSizeLabel: DesktopFolder.pageSizeLabel,
      pageSize: _size,
      pageSizes: DesktopFolder.pageSizes,
      onPageSizeChanged: (size) => setState(() {
        _size = size;
        _index = 0;
      }),
      loading: widget.loading,
      enabled: widget.enabled,
    );
  }
}
