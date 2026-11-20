import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/components/actions/action_knobs.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/data_display/data_display_knobs.dart';
import 'package:kezin_widgetbook/src/components/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Components → Scaffolds`: the mobile scaffolds of page
/// `03 — Base · Mobile`, one use case per Figma variant, each in a stage
/// with a container-width knob. App bars sit in a 360 high page so scroll
/// states can be tried. Sample texts are catalogue content, not app text.
abstract final class ScaffoldsFolder {
  static const String name = 'Scaffolds';

  /// Families in the order of `component-catalog.md` (mobile list).
  static const List<String> families = [
    'AppBar Compact',
    'AppBar Large',
    'AppBar Modal',
    'PageHeader',
    'BottomActionBar',
    'PhotoUpload',
    'Pagination',
  ];

  static const String compactTitle = 'Активности';
  static const String largeTitle = 'Главная';
  static const String modalTitle = 'Редактирование';
  static const String cancelLabel = 'Отмена';
  static const String confirmLabel = 'Готово';
  static const String addLabel = 'Добавить';
  static const String moreLabel = 'Ещё действия';
  static const String searchPlaceholder = 'Поиск встреч';
  static const String rowLabel = 'Строка';
  static const String primaryLabel = 'Продолжить';
  static const String secondaryLabel = 'Назад';
  static const String stackedSecondaryLabel = 'Позже';
  static const String longPrimaryLabel = 'Записаться и отметиться сейчас';
  static const String longSecondaryLabel = 'Вернуться к описанию встречи';
  static const String photoLabel = 'Фотография';
  static const String photoHint = 'Добавьте фотографию';
  static const String chooseLabel = 'Выбрать файл';
  static const String requirements = 'JPG, PNG · до 10 МБ';
  static const String filename = 'photo.jpg';
  static const String uploadLabel = 'Загрузить';
  static const String removeLabel = 'Удалить';
  static const String cancelUploadLabel = 'Отменить';
  static const Map<KezinPhotoUploadStatus, String> statusTexts = {
    KezinPhotoUploadStatus.selected: 'Готово к загрузке',
    KezinPhotoUploadStatus.uploading: 'Загружаем фото…',
    KezinPhotoUploadStatus.uploaded: 'Фото загружено',
    KezinPhotoUploadStatus.error: 'Не удалось загрузить фото.',
  };

  /// The PhotoUpload use case with a preview image.
  static const String previewUseCase = 'Uploaded Preview';

  /// Height of the page that holds an app bar.
  static const double pageHeight = 360;

  /// Figma `Layout` of `Mobile/BottomActionBar`: (secondary, stacked).
  static const Map<String, (bool, bool)> bottomBarVariants = {
    'Single': (false, false),
    'Row': (true, false),
    'Stacked': (true, true),
  };

  /// Figma `Position` × `Async` of `Mobile/Pagination` (0-based page of 12).
  static const Map<String, (int, bool)> paginationVariants = {
    'First': (0, false),
    'Middle': (5, false),
    'Last': (11, false),
    'Loading': (5, true),
  };
  static const int pageCount = 12;

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _compact(),
      _large(),
      _modal(),
      _pageHeader(),
      _bottomActionBar(),
      _photoUpload(),
      _pagination(),
    ],
  );

  /// Figma `Action 1` (Add) and `Action 2` (More).
  static final List<Widget> _allActions = [
    KezinIconButton(
      icon: KezinIcons.add,
      semanticLabel: addLabel,
      type: KezinButtonType.text,
      onPressed: () {},
    ),
    KezinIconButton(
      icon: KezinIcons.moreVert,
      semanticLabel: moreLabel,
      type: KezinButtonType.text,
      onPressed: () {},
    ),
  ];

  /// The `Actions` knob: how many of [_allActions] the bar shows.
  static int _actionCount(BuildContext context) =>
      context.knobs.object.dropdown(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Actions',
        options: const [0, 1, 2],
        initialOption: 2,
        labelBuilder: (value) => '$value',
      );

  static String _title(BuildContext context, String initial) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.string(label: 'Title', initialValue: initial);

  static WidgetbookComponent _compact() => WidgetbookComponent(
    name: 'AppBar Compact',
    useCases: [
      for (final scrolled in [false, true])
        WidgetbookUseCase(
          name: scrolled ? 'Scrolled' : 'Default',
          builder: (context) {
            final title = _title(context, compactTitle);
            final showBack = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Navigation',
              initialValue: true,
            );
            final actions = _allActions.take(_actionCount(context)).toList();
            return ActionStage(
              width: ActionKnobs.width(context),
              child: _Page(
                child: _ScrolledPage(
                  offset: scrolled ? pageHeight / 2 : 0,
                  appBar: KezinSliverAppBar(
                    title: title,
                    showBack: showBack,
                    onBack: () {},
                    actions: actions,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _large() => WidgetbookComponent(
    name: 'AppBar Large',
    useCases: [
      for (final collapsing in [false, true])
        WidgetbookUseCase(
          name: collapsing ? 'Collapsing' : 'Default',
          builder: (context) {
            final title = _title(context, largeTitle);
            final actions = _allActions.take(_actionCount(context)).toList();
            return ActionStage(
              width: ActionKnobs.width(context),
              child: _Page(
                child: collapsing
                    ? CustomScrollView(
                        slivers: [
                          KezinSliverLargeAppBar(
                            title: title,
                            actions: actions,
                          ),
                          const _Rows(),
                        ],
                      )
                    : Scaffold(
                        appBar: KezinLargeAppBar(
                          title: title,
                          actions: actions,
                        ),
                        body: const CustomScrollView(slivers: [_Rows()]),
                      ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _modal() => WidgetbookComponent(
    name: 'AppBar Modal',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final title = _title(context, modalTitle);
          final showConfirm = context.knobs.boolean(
            // Widgetbook knob name. hardcoded-ui-text: allow
            label: 'Show Confirm',
            initialValue: true,
          );
          final confirmEnabled = ActionKnobs.enabled(context);
          final loading = ActionKnobs.loading(context);
          return ActionStage(
            width: ActionKnobs.width(context),
            child: _Page(
              child: Scaffold(
                appBar: KezinModalAppBar(
                  title: title,
                  cancelLabel: cancelLabel,
                  onCancel: () {},
                  confirmLabel: showConfirm ? confirmLabel : null,
                  onConfirm: confirmEnabled ? () {} : null,
                  confirmLoading: loading,
                ),
                body: const CustomScrollView(slivers: [_Rows()]),
              ),
            ),
          );
        },
      ),
    ],
  );

  static WidgetbookComponent _pageHeader() => WidgetbookComponent(
    name: 'PageHeader',
    useCases: [
      for (final large in [true, false])
        WidgetbookUseCase(
          name: large ? 'Large' : 'Compact',
          builder: (context) {
            final title = _title(context, large ? largeTitle : compactTitle);
            final showSearch = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Search',
              initialValue: true,
            );
            final actions = _allActions.take(_actionCount(context)).toList();
            return ActionStage(
              width: ActionKnobs.width(context),
              child: KezinPageHeader(
                appBar: large
                    ? KezinLargeAppBar(title: title, actions: actions)
                    : KezinAppBar(
                        title: title,
                        showBack: true,
                        onBack: () {},
                        actions: actions,
                      ),
                search: showSearch
                    ? const KezinSearchBar(placeholder: searchPlaceholder)
                    : null,
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _bottomActionBar() => WidgetbookComponent(
    name: 'BottomActionBar',
    useCases: [
      for (final MapEntry(key: variant, value: (secondary, stacked))
          in bottomBarVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final safeArea = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Safe Area',
              initialValue: true,
            );
            final onPressed = ActionKnobs.onPressed(context);
            final loading = ActionKnobs.loading(context);
            final long = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Long labels',
            );
            final media = MediaQuery.of(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              // A phone's bottom inset, so Show Safe Area has one to keep.
              child: MediaQuery(
                data: media.copyWith(
                  padding: media.padding.copyWith(
                    bottom: KezinSpacing.spacing32,
                  ),
                ),
                child: KezinBottomActionBar(
                  primary: KezinBottomAction(
                    label: long ? longPrimaryLabel : primaryLabel,
                    onPressed: onPressed,
                    loading: loading,
                  ),
                  secondary: secondary
                      ? KezinBottomAction(
                          label: long
                              ? longSecondaryLabel
                              : stacked
                              ? stackedSecondaryLabel
                              : secondaryLabel,
                          onPressed: onPressed,
                        )
                      : null,
                  stacked: stacked,
                  safeArea: safeArea,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _photoUpload() => WidgetbookComponent(
    name: 'PhotoUpload',
    useCases: [
      for (final (status, withPreview) in [
        for (final status in KezinPhotoUploadStatus.values) (status, false),
        (KezinPhotoUploadStatus.uploaded, true),
      ])
        WidgetbookUseCase(
          name: withPreview
              ? previewUseCase
              : '${status.name[0].toUpperCase()}${status.name.substring(1)}',
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: KezinPhotoUpload(
              label: photoLabel,
              hint: photoHint,
              chooseLabel: chooseLabel,
              requirements: requirements,
              status: status,
              preview: withPreview ? DataDisplayKnobs.photo : null,
              filename: filename,
              statusText: statusTexts[status],
              progress: context.knobs.double.slider(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Progress',
                initialValue: 0.5,
              ),
              uploadLabel: uploadLabel,
              removeLabel: removeLabel,
              cancelLabel: cancelUploadLabel,
              onChoose: () {},
              onUpload: () {},
              onRemove: () {},
              onCancel: () {},
              enabled: ActionKnobs.enabled(context),
            ),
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
              width: ActionKnobs.width(context),
              child: SelectionValueHost<int>(
                initialValue: index,
                builder: (context, value, onChanged) => KezinPagination(
                  currentIndex: value,
                  pageCount: pageCount,
                  onChanged: onChanged,
                  loading: loading,
                  enabled: enabled,
                ),
              ),
            );
          },
        ),
    ],
  );
}

/// A [ScaffoldsFolder.pageHeight] high page around an app bar.
class _Page extends StatelessWidget {
  const _Page({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: ScaffoldsFolder.pageHeight,
    child: Material(color: context.kezinColors.surface, child: child),
  );
}

/// Sample rows to scroll under an app bar.
class _Rows extends StatelessWidget {
  const _Rows();

  @override
  Widget build(BuildContext context) => SliverList.list(
    children: [
      for (var i = 1; i <= 30; i++)
        Padding(
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          child: Text('${ScaffoldsFolder.rowLabel} $i'),
        ),
    ],
  );
}

/// Rows under a sliver [appBar], scrolled to [offset]; owns and disposes
/// its scroll controller.
class _ScrolledPage extends StatefulWidget {
  const _ScrolledPage({required this.offset, required this.appBar});

  final double offset;
  final Widget appBar;

  @override
  State<_ScrolledPage> createState() => _ScrolledPageState();
}

class _ScrolledPageState extends State<_ScrolledPage> {
  late final ScrollController _controller = ScrollController(
    initialScrollOffset: widget.offset,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    controller: _controller,
    slivers: [widget.appBar, const _Rows()],
  );
}
