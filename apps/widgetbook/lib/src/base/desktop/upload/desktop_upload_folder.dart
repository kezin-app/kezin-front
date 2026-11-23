import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Desktop / Upload`: `Desktop/FileUpload` and
/// `Desktop/PhotoUpload` of page `02 — Base · Desktop`, one use case per
/// Figma variant. Sample texts are catalogue content, not app text.
abstract final class DesktopUploadFolder {
  static const String name = 'Upload';

  /// Families in catalogue order.
  static const List<String> families = [
    'FileUpload',
    'PhotoUpload',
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

  static List<WidgetbookComponent> components() => [
    _fileUpload(),
    _photoUpload(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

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
}
