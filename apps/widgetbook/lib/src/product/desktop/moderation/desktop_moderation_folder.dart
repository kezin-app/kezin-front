import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Product / Desktop / Moderation`: the moderation queue components of the
/// Web Admin (BRQ-13 S1, A2, A3): `DeadlineBadge`, `QueueTable`,
/// `QueueFilterContent` and the case view parts `CaseSection`, `CaseFacts`,
/// `CaseTimeline`, `CaseListTable` and the `ActionForm` of the action dialog
/// (story 202.4), one use case per deadline state and
/// per table state. They are composed from design-system components and are
/// still to be drawn in Figma (deferred-work entries of stories 202.1 and
/// 202.2). Sample texts are catalogue content, not app text.
abstract final class DesktopModerationFolder {
  static const String name = 'Moderation';

  /// Families in catalogue order.
  static const List<String> families = [
    'DeadlineBadge',
    'QueueTable',
    'QueueFilterContent',
    'CaseSection',
    'CaseFacts',
    'CaseTimeline',
    'CaseListTable',
    'ActionForm',
  ];

  static const List<double> badgeWidths = [240, 160];

  static const List<double> tableWidths = [1400, 1152];

  static const List<double> filterWidths = [400, 520];

  static const double tableHeight = 560;

  static const List<double> caseWidths = [720, 480];

  static const List<String> actionFormStates = [
    'Warn',
    'Suspend',
    'Restore',
    'Error',
  ];

  static const KezinCaseListTableLabels caseListLabels =
      KezinCaseListTableLabels(
        tableLabel: 'Обращения группы',
        caseColumn: 'Обращение',
        kindColumn: 'Тип',
        targetColumn: 'Объект',
        reporterColumn: 'Автор жалобы',
        statusColumn: 'Статус',
        severityColumn: 'Серьёзность',
        deadlineColumn: 'Юридический срок',
      );

  static const List<KezinCaseFact> sampleFacts = [
    KezinCaseFact(label: 'Категория', value: 'Спам'),
    KezinCaseFact(label: 'Серьёзность', value: 'S2'),
    KezinCaseFact(label: 'Исполнитель', value: 'Не назначено'),
    KezinCaseFact(
      label: 'Юридический срок',
      value: 'Просрочено на 2 дня',
      isAlert: true,
    ),
  ];

  static const List<KezinCaseTimelineEntry> sampleTimeline = [
    KezinCaseTimelineEntry(
      statusLabel: 'Получено',
      timeLabel: '1 нояб., 10:00',
    ),
    KezinCaseTimelineEntry(
      statusLabel: 'Рассмотрено',
      timeLabel: '2 нояб., 12:30',
      actorLabel: 'Модератор',
    ),
  ];

  static const List<String> listStates = ['Default', 'Loading', 'Empty'];

  static List<KezinCaseListRow> sampleCases() => [
    for (final (index, name) in ['Айгерим', 'Дамир', 'Марат'].indexed)
      KezinCaseListRow(
        id: 'case-$index',
        caseNumberLabel: 'C-2026-04${index + 10}',
        caseKindLabel: 'Жалоба',
        statusLabel: 'Получено',
        severityLabel: 'S2',
        targetLabel: 'Пикник на крыше',
        reporterLabel: name,
        deadline: KezinQueueDeadline(
          relativeLabel: 'через ${index + 2} дня',
          absoluteLabel: '${index + 5} дек., 10:00',
        ),
      ),
  ];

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
    _caseSection(),
    _caseFacts(),
    _caseTimeline(),
    _caseListTable(),
    _actionForm(),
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

  static WidgetbookComponent _caseSection() => WidgetbookComponent(
    name: 'CaseSection',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, caseWidths),
          child: const Padding(
            padding: EdgeInsets.all(KezinSpacing.spacing16),
            child: KezinCaseSection(
              title: 'Автор жалобы',
              child: Text('Айгерим, 3 жалобы за последний год.'),
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _caseFacts() => WidgetbookComponent(
    name: 'CaseFacts',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, caseWidths),
          child: const Padding(
            padding: EdgeInsets.all(KezinSpacing.spacing16),
            child: KezinCaseFacts(facts: sampleFacts),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _caseTimeline() => WidgetbookComponent(
    name: 'CaseTimeline',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: _width(context, caseWidths),
          child: const Padding(
            padding: EdgeInsets.all(KezinSpacing.spacing16),
            child: KezinCaseTimeline(
              label: 'История обращения',
              entries: sampleTimeline,
            ),
          ),
        ),
      ),
      WidgetbookUseCase(
        name: 'Empty',
        builder: (context) => ActionStage(
          width: _width(context, caseWidths),
          child: const Padding(
            padding: EdgeInsets.all(KezinSpacing.spacing16),
            child: KezinCaseTimeline(
              label: 'История обращения',
              entries: [],
              emptyLabel: 'Шагов пока нет.',
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _caseListTable() => WidgetbookComponent(
    name: 'CaseListTable',
    useCases: [
      for (final state in listStates)
        WidgetbookUseCase(
          name: state,
          builder: (context) => ActionStage(
            width: _width(context, tableWidths),
            child: SizedBox(
              height: tableHeight,
              child: KezinCaseListTable(
                rows: state == 'Default' ? sampleCases() : const [],
                labels: caseListLabels,
                empty: const KezinTableMessage(
                  title: 'Обращений нет',
                  description: 'В этой группе пока нет обращений.',
                ),
                loading: state == 'Loading',
                onRowTap: (_) {},
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _actionForm() => WidgetbookComponent(
    name: 'ActionForm',
    useCases: [
      for (final state in actionFormStates)
        WidgetbookUseCase(
          name: state,
          builder: (context) => ActionStage(
            width: _width(context, caseWidths),
            child: Padding(
              padding: const EdgeInsets.all(KezinSpacing.spacing16),
              child: _ActionFormHost(state: state),
            ),
          ),
        ),
    ],
  );
}

/// Holds the controllers so the fields can be typed in.
class _ActionFormHost extends StatefulWidget {
  const _ActionFormHost({required this.state});

  final String state;

  @override
  State<_ActionFormHost> createState() => _ActionFormHostState();
}

class _ActionFormHostState extends State<_ActionFormHost> {
  final _reason = TextEditingController();
  final _days = TextEditingController(text: '14');
  Object? _type;
  String? _rule;
  bool _minor = false;

  @override
  void initState() {
    super.initState();
    _type = switch (widget.state) {
      'Suspend' => 'suspend',
      'Restore' => 'restore',
      _ => 'warn',
    };
    _rule = widget.state == 'Restore' ? null : 'P6';
  }

  @override
  void dispose() {
    _reason.dispose();
    _days.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suspend = widget.state == 'Suspend';
    final restore = widget.state == 'Restore';
    final failed = widget.state == 'Error';
    return KezinModerationActionForm<Object>(
      typeLabel: 'Действие',
      typeOptions: const [
        KezinSelectOption(value: 'warn', label: 'Предупредить'),
        KezinSelectOption(value: 'suspend', label: 'Приостановить аккаунт'),
        KezinSelectOption(value: 'restore', label: 'Восстановить'),
      ],
      type: _type,
      onTypeChanged: restore ? null : (value) => setState(() => _type = value),
      ruleLabel: 'Правило',
      ruleOptions: const [
        KezinSelectOption(value: 'P6', label: 'P6 · Мошенничество и обман'),
        KezinSelectOption(value: 'P12', label: 'P12 · Травля и угрозы'),
      ],
      rule: _rule,
      onRuleChanged: (value) => setState(() => _rule = value),
      ruleRequired: !restore,
      ruleError: failed ? 'Выберите правило' : null,
      reasonLabel: 'Основание',
      reasonController: _reason,
      reasonRequired: !restore,
      reasonError: failed ? 'Опишите основание' : null,
      reasonMaxLength: 1000,
      duration: suspend
          ? KezinActionTextInput(
              label: 'Срок, дней',
              controller: _days,
              helperText: 'От 7 до 90 дней.',
              digitsOnly: true,
            )
          : null,
      flag: suspend
          ? KezinActionFlag(
              label: 'Подозрение на несовершеннолетнего',
              helperText: 'Запускает проверку возраста на 7 дней.',
              value: _minor,
              onChanged: (value) => setState(() => _minor = value),
            )
          : null,
      noticeTitle: suspend ? 'Что произойдёт' : null,
      notice: suspend
          ? 'Будущие опубликованные встречи снимутся с публикации, '
                'участники получат уведомление, чаты будут заморожены.'
          : null,
      errorTitle: failed ? 'Действие не применено' : null,
      errorMessage: failed ? 'Повторите попытку.' : null,
    );
  }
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
