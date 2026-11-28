import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Desktop / Moderation`: the moderation queue components of the
/// Web Admin (BRQ-13 S1, A2): `DeadlineBadge`, `QueueTable` and
/// `QueueFilterContent`, one use case per deadline state and per table
/// state. They are composed from design-system components and are still to
/// be drawn in Figma (deferred-work entry of story 202.1). Sample texts are
/// catalogue content, not app text.
abstract final class DesktopModerationFolder {
  static const String name = 'Moderation';

  /// Families in catalogue order.
  static const List<String> families = [
    'DeadlineBadge',
    'QueueTable',
    'QueueFilterContent',
  ];

  static const List<double> badgeWidths = [240, 160];

  static const List<double> tableWidths = [1400, 1152];

  static const List<double> filterWidths = [400, 520];

  static const double tableHeight = 560;

  static const String legalDeadline = 'Юридический срок';

  static const String overdueMarker = 'Просрочено';

  static const String alertedMarker = 'Использовано 80 % времени';

  /// Figma `State` of `Product/Desktop/Moderation/DeadlineBadge`.
  static const Map<String, KezinDeadlineTone> badgeStates = {
    // hardcoded-ui-text: allow
    'Normal': KezinDeadlineTone.normal,
    // hardcoded-ui-text: allow
    'Alerted': KezinDeadlineTone.alerted,
    // hardcoded-ui-text: allow
    'Overdue': KezinDeadlineTone.overdue,
  };

  static const KezinQueueTableLabels tableLabels = KezinQueueTableLabels(
    tableLabel: 'Очередь модерации',
    caseColumn: 'Обращение',
    kindColumn: 'Тип',
    targetColumn: 'Объект',
    categoryColumn: 'Категория',
    severityColumn: 'Серьёзность',
    statusColumn: 'Статус',
    reportsColumn: 'Жалоб',
    assigneeColumn: 'Исполнитель',
    legalDeadlineColumn: legalDeadline,
    targetDeadlineColumn: 'Целевой срок',
    emptyValue: '—',
  );

  static const KezinTableMessage emptyMessage = KezinTableMessage(
    title: 'Очередь пуста',
    description: 'Открытых обращений нет.',
  );

  static KezinQueueRow _row(
    String id, {
    required String number,
    required String title,
    required KezinDeadlineTone tone,
    String itemKind = 'Обращение',
    String caseKind = 'Жалоба',
    int reports = 1,
  }) => KezinQueueRow(
    id: id,
    itemKindLabel: itemKind,
    caseNumberLabel: number,
    caseKindLabel: caseKind,
    targetTypeLabel: 'Встреча',
    title: title,
    categoryLabel: 'Спам',
    severityLabel: 'S2',
    statusLabel: 'Получено',
    reportsCount: reports,
    assigneeLabel: 'Не назначено',
    isOverdue: tone == KezinDeadlineTone.overdue,
    legalDeadline: KezinQueueDeadline(
      relativeLabel: tone == KezinDeadlineTone.overdue
          ? 'просрочено на 2 дня'
          : 'через 4 дня',
      absoluteLabel: '1 дек., 10:00',
      tone: tone,
      markerLabel: switch (tone) {
        KezinDeadlineTone.overdue => overdueMarker,
        KezinDeadlineTone.alerted => alertedMarker,
        KezinDeadlineTone.normal => null,
      },
    ),
    targetDeadline: const KezinQueueDeadline(
      relativeLabel: 'через 1 день',
      absoluteLabel: '28 нояб., 18:00',
    ),
  );

  /// Overdue first, as the server sorts by the legal deadline.
  static final List<KezinQueueRow> sampleRows = [
    _row(
      '1',
      number: 'C-2026-0412',
      title: 'Йога на закате',
      tone: KezinDeadlineTone.overdue,
    ),
    _row(
      '2',
      number: 'C-2026-0418',
      title: 'Настольные игры',
      tone: KezinDeadlineTone.alerted,
      caseKind: 'Апелляция',
    ),
    _row(
      '3',
      number: '—',
      title: 'Дубли жалоб на встречу',
      tone: KezinDeadlineTone.normal,
      itemKind: 'Группа обращений',
      reports: 4,
    ),
  ];

  /// Figma `State` of `Product/Desktop/Moderation/QueueTable`.
  static const List<String> tableStates = [
    'Default',
    'Loading',
    'Empty',
    'Error',
  ];

  static const List<KezinFilterOption> severityOptions = [
    KezinFilterOption(id: 'all', label: 'Все'),
    KezinFilterOption(id: 's1', label: 'S1'),
    KezinFilterOption(id: 's2', label: 'S2'),
  ];

  static const List<KezinFilterOption> statusOptions = [
    KezinFilterOption(id: 'all', label: 'Все'),
    KezinFilterOption(id: 'received', label: 'Получено'),
    KezinFilterOption(id: 'triaged', label: 'Рассмотрено'),
  ];

  static double _width(BuildContext context, List<double> widths) =>
      context.knobs.object.segmented(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Container width',
        options: widths,
        initialOption: widths.first,
        labelBuilder: (value) => value.toStringAsFixed(0),
      );

  static List<WidgetbookComponent> components() => [
    _deadlineBadge(),
    _queueTable(),
    _queueFilterContent(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _deadlineBadge() => WidgetbookComponent(
    name: 'DeadlineBadge',
    useCases: [
      for (final MapEntry(key: name, value: tone) in badgeStates.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: _width(context, badgeWidths),
            child: Padding(
              padding: const EdgeInsets.all(KezinSpacing.spacing16),
              child: KezinDeadlineBadge(
                deadlineLabel: legalDeadline,
                relativeLabel: tone == KezinDeadlineTone.overdue
                    ? 'просрочено на 2 дня'
                    : 'через 4 дня',
                absoluteLabel: '1 дек., 10:00',
                tone: tone,
                markerLabel: switch (tone) {
                  KezinDeadlineTone.overdue => overdueMarker,
                  KezinDeadlineTone.alerted => alertedMarker,
                  KezinDeadlineTone.normal => null,
                },
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _queueTable() => WidgetbookComponent(
    name: 'QueueTable',
    useCases: [
      for (final state in tableStates)
        WidgetbookUseCase(
          name: state,
          builder: (context) => ActionStage(
            width: _width(context, tableWidths),
            child: SizedBox(
              height: tableHeight,
              child: KezinQueueTable(
                rows: state == 'Default' ? sampleRows : const [],
                labels: tableLabels,
                empty: emptyMessage,
                loading: state == 'Loading',
                error: state == 'Error'
                    ? KezinTableMessage(
                        title: 'Не удалось загрузить очередь',
                        description: 'Проверьте соединение и повторите.',
                        actionLabel: 'Повторить',
                        onAction: () {},
                      )
                    : null,
                onRowTap: (_) {},
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _queueFilterContent() => WidgetbookComponent(
    name: 'QueueFilterContent',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, filterWidths),
          child: const _QueueFilterHost(),
        ),
      ),
    ],
  );
}

/// Holds the selections so taps change them.
class _QueueFilterHost extends StatefulWidget {
  const _QueueFilterHost();

  @override
  State<_QueueFilterHost> createState() => _QueueFilterHostState();
}

class _QueueFilterHostState extends State<_QueueFilterHost> {
  String _severity = 'all';
  String _status = 'all';
  bool _overdueOnly = false;

  @override
  Widget build(BuildContext context) => KezinQueueFilterContent(
    groups: [
      KezinQueueFilterGroup(
        title: 'Серьёзность',
        options: DesktopModerationFolder.severityOptions,
        selectedId: _severity,
        onSelected: (id) => setState(() => _severity = id),
      ),
      KezinQueueFilterGroup(
        title: 'Статус',
        options: DesktopModerationFolder.statusOptions,
        selectedId: _status,
        onSelected: (id) => setState(() => _status = id),
      ),
    ],
    overdueOnlyLabel: 'Только просроченные',
    overdueOnly: _overdueOnly,
    onOverdueOnlyChanged: (value) => setState(() => _overdueOnly = value),
  );
}
