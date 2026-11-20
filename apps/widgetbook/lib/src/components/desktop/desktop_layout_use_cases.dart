import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/components/actions/action_knobs.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The desktop scaffolds of page `02 — Base · Desktop` in
/// `Components → Desktop`: FileUpload, PhotoUpload, PageLayout, SplitPane
/// and ResizablePanel, one use case per Figma variant. Sample texts are
/// catalogue content, not app text.
abstract final class DesktopLayoutUseCases {
  static const List<String> families = [
    'FileUpload',
    'PhotoUpload',
    'PageLayout',
    'SplitPane',
    'ResizablePanel',
  ];

  static const String fileTitle = 'Добавьте файл';
  static const String fileUploadedTitle = 'Файл загружен';
  static const String filePrompt = 'Выберите файл или перетащите его сюда.';
  static const String fileHint = 'PDF, PNG, JPG · до 10 МБ';
  static const String fileDetails = 'document.pdf · 2.4 МБ';
  static const String fileProgress = 'Загрузка · 60%';
  static const String fileError = 'Файл слишком большой. Максимум 10 МБ.';
  static const String chooseFile = 'Выбрать файл';
  static const String replaceFile = 'Заменить файл';
  static const String retry = 'Повторить';
  static const String remove = 'Удалить';

  static const String photoLabel = 'Фотография';
  static const String photoHint = 'Добавьте фотографию';
  static const String choosePhoto = 'Выбрать фото';
  static const String photoRequirements = 'JPG, PNG · до 10 МБ';
  static const String photoFilename = 'photo.jpg';
  static const String upload = 'Загрузить';
  static const String removePhoto = 'Удалить фото';
  static const String cancel = 'Отмена';
  static const Map<KezinPhotoUploadStatus, String> photoStatusTexts = {
    KezinPhotoUploadStatus.selected: 'Готово к загрузке',
    KezinPhotoUploadStatus.uploading: 'Загружаем фото…',
    KezinPhotoUploadStatus.uploaded: 'Фото загружено',
    KezinPhotoUploadStatus.error: 'Не удалось загрузить фото.',
  };

  static const String navigationSlot = 'Navigation';
  static const String headerSlot = 'Header';
  static const String bodySlot = 'Body';
  static const String leadingTitle = 'Основная панель';
  static const String trailingTitle = 'Дополнительная панель';
  static const String panelTitle = 'Название панели';
  static const String panelContent =
      'Здесь можно разместить пояснение, список или произвольный контент.';

  /// Figma `Status` × `Interaction=Drag Over` of `Desktop/FileUpload`:
  /// (status, drag over).
  static const Map<String, (KezinFileUploadStatus, bool)> fileVariants = {
    'Idle': (KezinFileUploadStatus.idle, false),
    'Drag Over': (KezinFileUploadStatus.idle, true),
    'Uploading': (KezinFileUploadStatus.uploading, false),
    'Uploaded': (KezinFileUploadStatus.uploaded, false),
    'Error': (KezinFileUploadStatus.error, false),
  };

  /// Figma `Status` of `Desktop/PhotoUpload`.
  static const Map<String, KezinPhotoUploadStatus> photoVariants = {
    'Empty': KezinPhotoUploadStatus.empty,
    'Selected': KezinPhotoUploadStatus.selected,
    'Uploading': KezinPhotoUploadStatus.uploading,
    'Uploaded': KezinPhotoUploadStatus.uploaded,
    'Error': KezinPhotoUploadStatus.error,
  };

  /// Figma `Container` of `Desktop/PageLayout`.
  static const Map<String, KezinPageContainer> pageVariants = {
    'Reading': KezinPageContainer.reading,
    'Standard': KezinPageContainer.standard,
    'Wide': KezinPageContainer.wide,
  };

  /// Figma `Ratio` of `Desktop/SplitPane`.
  static const Map<String, KezinSplitPaneRatio> splitVariants = {
    'Left Wide': KezinSplitPaneRatio.leftWide,
    'Balanced': KezinSplitPaneRatio.balanced,
    'Right Wide': KezinSplitPaneRatio.rightWide,
  };

  /// `Desktop/ResizablePanel` use cases: (expanded, resize edge).
  static const Map<String, (bool, KezinPanelResizeEdge)> panelVariants = {
    'Expanded': (true, KezinPanelResizeEdge.none),
    'Collapsed': (false, KezinPanelResizeEdge.none),
    'Resizable': (true, KezinPanelResizeEdge.end),
    'Resizable Start': (true, KezinPanelResizeEdge.start),
  };

  /// Page widths of the PageLayout stage: Figma 1440, tablet, compact.
  static const List<double> pageWidths = [1440, 1000, 480];
  static const double pageHeight = 640;

  /// Stand-in widths of the Sidebar and the Rail slots.
  static const double sidebarWidth = 240;
  static const double railWidth = 80;
  static const double splitWidth = 900;
  static const double splitHeight = 360;
  static const double panelStageWidth = 900;

  static List<WidgetbookComponent> components() => [
    _fileUpload(),
    _photoUpload(),
    _pageLayout(),
    _splitPane(),
    _resizablePanel(),
  ];

  static WidgetbookComponent _fileUpload() => WidgetbookComponent(
    name: 'FileUpload',
    useCases: [
      for (final MapEntry(key: name, value: (status, dragOver))
          in fileVariants.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) {
            void callback() {}
            return ActionStage(
              width: KezinSize.fileUploadDefaultWidth,
              child: KezinFileUpload(
                title: fileTitle,
                uploadedTitle: fileUploadedTitle,
                description: filePrompt,
                hint: fileHint,
                chooseLabel: chooseFile,
                status: status,
                fileDetails: fileDetails,
                progress: 0.6,
                progressLabel: fileProgress,
                errorText: fileError,
                replaceLabel: replaceFile,
                retryLabel: retry,
                removeLabel:
                    context.knobs.boolean(
                      // Widgetbook knob name. hardcoded-ui-text: allow
                      label: 'Show Remove',
                    )
                    ? remove
                    : null,
                onChoose: callback,
                onRetry: callback,
                onRemove: callback,
                dragOver: dragOver,
                enabled: ActionKnobs.enabled(context),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _photoUpload() => WidgetbookComponent(
    name: 'PhotoUpload',
    useCases: [
      for (final MapEntry(key: name, value: status) in photoVariants.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) {
            void callback() {}
            return ActionStage(
              width: KezinSize.desktopPhotoUploadDefaultWidth,
              child: KezinDesktopPhotoUpload(
                label: photoLabel,
                hint: photoHint,
                chooseLabel: choosePhoto,
                requirements: photoRequirements,
                status: status,
                filename: photoFilename,
                statusText: photoStatusTexts[status],
                progress: 0.5,
                uploadLabel: status == KezinPhotoUploadStatus.error
                    ? retry
                    : upload,
                removeLabel: removePhoto,
                cancelLabel: cancel,
                onChoose: callback,
                onUpload: callback,
                onRemove: callback,
                onCancel: callback,
                dragOver: context.knobs.boolean(
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  label: 'Drag Over',
                ),
                enabled: ActionKnobs.enabled(context),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _pageLayout() => WidgetbookComponent(
    name: 'PageLayout',
    useCases: [
      for (final MapEntry(key: name, value: container) in pageVariants.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) {
            final width = context.knobs.object.segmented(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Page width',
              options: pageWidths,
              initialOption: pageWidths.first,
              labelBuilder: (value) => value.toStringAsFixed(0),
            );
            final showNavigation = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Navigation',
              initialValue: true,
            );
            final showHeader = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Header',
              initialValue: true,
            );
            final scrollable = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Scrollable',
              initialValue: true,
            );
            return ActionStage(
              width: width,
              child: SizedBox(
                height: pageHeight,
                child: KezinPageLayout(
                  container: container,
                  scrollable: scrollable,
                  navigation: showNavigation
                      ? const _Slot(
                          label: navigationSlot,
                          width: sidebarWidth,
                        )
                      : null,
                  compactNavigation: showNavigation
                      ? const _Slot(
                          label: navigationSlot,
                          width: railWidth,
                        )
                      : null,
                  header: showHeader
                      ? const _Slot(
                          label: headerSlot,
                          height: KezinSpacing.spacing64,
                        )
                      : null,
                  body: _Slot(
                    label: '$bodySlot · $name',
                    height: scrollable ? pageHeight : null,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _splitPane() => WidgetbookComponent(
    name: 'SplitPane',
    useCases: [
      for (final MapEntry(key: name, value: ratio) in splitVariants.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: splitWidth,
            child: SizedBox(
              height: splitHeight,
              child: KezinSplitPane(
                ratio: ratio,
                leading: const _PanelDemo(
                  title: leadingTitle,
                  initiallyExpanded: true,
                ),
                trailing: const _PanelDemo(
                  title: trailingTitle,
                  initiallyExpanded: true,
                ),
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _resizablePanel() => WidgetbookComponent(
    name: 'ResizablePanel',
    useCases: [
      for (final MapEntry(key: name, value: (expanded, edge))
          in panelVariants.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: edge == KezinPanelResizeEdge.none
                ? KezinSize.resizablePanelDefaultWidth
                : panelStageWidth,
            child: _PanelDemo(
              title: panelTitle,
              initiallyExpanded: expanded,
              resizeEdge: edge,
              interactive: context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Interactive',
                initialValue: true,
              ),
            ),
          ),
        ),
    ],
  );
}

/// A Figma `.Shared/Internal/SlotPlaceholder`: an outlined box with its
/// slot name.
class _Slot extends StatelessWidget {
  const _Slot({required this.label, this.width, this.height});

  final String label;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = context.kezinColors;
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border.all(color: colors.outlineVariant),
          borderRadius: KezinShape.radiusMedium,
        ),
        child: Center(
          child: Text(
            label,
            style: context.kezinText.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// A resizable panel that owns its expansion (inert when not
/// [interactive]).
class _PanelDemo extends StatefulWidget {
  const _PanelDemo({
    required this.title,
    required this.initiallyExpanded,
    this.resizeEdge = KezinPanelResizeEdge.none,
    this.interactive = true,
  });

  final String title;
  final bool initiallyExpanded;
  final KezinPanelResizeEdge resizeEdge;

  /// False leaves the header inert (no `onExpandedChanged`).
  final bool interactive;

  @override
  State<_PanelDemo> createState() => _PanelDemoState();
}

class _PanelDemoState extends State<_PanelDemo> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  void didUpdateWidget(_PanelDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initiallyExpanded != widget.initiallyExpanded) {
      _expanded = widget.initiallyExpanded;
    }
  }

  @override
  Widget build(BuildContext context) => KezinResizablePanel(
    title: widget.title,
    expanded: _expanded,
    onExpandedChanged: widget.interactive
        ? (value) => setState(() => _expanded = value)
        : null,
    resizeEdge: widget.resizeEdge,
    child: const Text(DesktopLayoutUseCases.panelContent),
  );
}
