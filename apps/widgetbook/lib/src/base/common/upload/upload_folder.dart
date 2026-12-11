import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Upload`: `Shared/AttachmentCard` of page
/// `01 — Base · Shared`, one use case per `Type` and `Status` (`Interaction`
/// is runtime state). Sample texts are catalogue content, not app text.
abstract final class UploadFolder {
  static const String name = 'Upload';

  /// Families in catalogue order.
  static const List<String> families = ['AttachmentCard'];

  static const String fileName = 'Маршрут_Кок-Жайлау.pdf';

  static const String imageName = 'Встреча_в_горах.jpg';

  static const String size = '1,8 МБ';

  static const String uploadingText = 'Загружаем…';

  static const String errorMessage = 'Не удалось загрузить вложение';

  static const String retryLabel = 'Повторить';

  static const String removeLabel = 'Удалить вложение';

  /// Figma `Type` and `Status` variants, by use case name.
  static const Map<String, (KezinAttachmentType, KezinAttachmentStatus)>
  attachmentVariants = {
    'File Ready': (KezinAttachmentType.file, KezinAttachmentStatus.ready),
    'File Uploading': (
      KezinAttachmentType.file,
      KezinAttachmentStatus.uploading,
    ),
    'File Error': (KezinAttachmentType.file, KezinAttachmentStatus.error),
    'Image Ready': (KezinAttachmentType.image, KezinAttachmentStatus.ready),
    'Image Uploading': (
      KezinAttachmentType.image,
      KezinAttachmentStatus.uploading,
    ),
    'Image Error': (KezinAttachmentType.image, KezinAttachmentStatus.error),
  };

  static List<WidgetbookComponent> components() => [_attachmentCard()];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _attachmentCard() => WidgetbookComponent(
    name: 'AttachmentCard',
    useCases: [
      for (final MapEntry(key: variant, value: (type, status))
          in attachmentVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final image = type == KezinAttachmentType.image;
            final uploading = status == KezinAttachmentStatus.uploading;
            return ActionStage(
              width: ActionKnobs.width(context),
              child: KezinAttachmentCard(
                name: image ? imageName : fileName,
                details: uploading ? uploadingText : size,
                removeLabel: removeLabel,
                type: type,
                status: status,
                cover: image
                    ? Image(
                        image: DataDisplayKnobs.photo,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      )
                    : null,
                progress: uploading
                    ? context.knobs.double.slider(
                        // Widgetbook knob name. hardcoded-ui-text: allow
                        label: 'Progress',
                        initialValue: 0.5,
                      )
                    : null,
                progressLabel: uploading ? '50%' : null,
                errorMessage: errorMessage,
                retryLabel: retryLabel,
                onRemove: ActionKnobs.enabled(context) ? () {} : null,
                onRetry: ActionKnobs.enabled(context) ? () {} : null,
              ),
            );
          },
        ),
    ],
  );
}
