import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/actions/kezin_icon_button.dart';
import 'package:design_system/src/common/feedback/kezin_progress.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Type` of `Shared/AttachmentCard`.
enum KezinAttachmentType {
  /// A document: the `Info` icon Figma shows for a file.
  file,

  /// A picture: the `Image` icon and, when given, the cover above the row.
  image,
}

/// Figma property `Status` of `Shared/AttachmentCard`.
enum KezinAttachmentStatus {
  /// The attachment is uploaded.
  ready,

  /// The attachment is uploading: a linear progress under the row.
  uploading,

  /// The upload failed: the error message and a Retry text button.
  error,
}

/// `Shared/AttachmentCard` of page `01 — Base · Shared`: one attachment of
/// a form with its upload state.
///
/// Fills the width its parent gives and hugs its height: padding 16, gap
/// 12, Corner/Medium on `Surface Container`. The row holds the
/// icon of the [type] (24), the [name] (`title/small` `On Surface`) over
/// the [details] (`body/small` `On Surface Variant`, for example the size
/// or «Загружаем…») and the remove icon button. Per [status]:
/// - [KezinAttachmentStatus.uploading]: a linear [KezinProgress] below the
///   row, determinate for a [progress] from 0 to 1, indeterminate for
///   null; [progressLabel] is its `Percent` text.
/// - [KezinAttachmentStatus.error]: the [errorMessage] (`body/small`
///   `Error`, announced as a live region) and, when [retryLabel] is given, a
///   Text button calling [onRetry].
///
/// [KezinAttachmentType.image] shows the [cover] (160 high, Corner/Small
/// 8) above the row. [showRemove] false is `Show Remove=false`; a null
/// [onRemove] disables the button, and so does a null [onRetry] for Retry.
/// All texts come from the caller; [removeLabel] is the accessible name
/// of the icon-only remove button.
class KezinAttachmentCard extends StatelessWidget {
  const KezinAttachmentCard({
    required this.name,
    required this.removeLabel,
    this.details,
    this.type = KezinAttachmentType.file,
    this.status = KezinAttachmentStatus.ready,
    this.cover,
    this.progress,
    this.progressLabel,
    this.errorMessage,
    this.retryLabel,
    this.showRemove = true,
    this.onRemove,
    this.onRetry,
    super.key,
  }) : assert(name != '', 'An attachment card needs a name'),
       assert(removeLabel != '', 'The remove button needs a label'),
       assert(
         progress == null || (progress >= 0 && progress <= 1),
         'progress runs from 0 to 1',
       ),
       assert(
         status != KezinAttachmentStatus.error || errorMessage != null,
         'The error status needs an errorMessage',
       );

  /// Figma `Filename`.
  final String name;

  /// Accessible name of the remove icon button, for example «Удалить
  /// вложение».
  final String removeLabel;

  /// Figma `Details`: the size, or the progress text while uploading.
  final String? details;

  /// Figma `Type`.
  final KezinAttachmentType type;

  /// Figma `Status`.
  final KezinAttachmentStatus status;

  /// Figma `Cover` of the image type; the caller picks the picture. Not
  /// drawn for [KezinAttachmentType.file].
  final Widget? cover;

  /// Upload progress from 0 to 1 while uploading; null is indeterminate.
  final double? progress;

  /// Figma `Percent` of the progress, formatted by the caller.
  final String? progressLabel;

  /// Figma error text of the error status.
  final String? errorMessage;

  /// Label of the Retry button of the error status; null for an error that
  /// trying again cannot fix, which shows no button.
  final String? retryLabel;

  /// Figma `Show Remove`.
  final bool showRemove;

  final VoidCallback? onRemove;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.kezinColors;
    final text = context.kezinText;
    final cover = this.cover;
    final details = this.details;
    final errorMessage = this.errorMessage;
    final retryLabel = this.retryLabel;
    final image = type == KezinAttachmentType.image;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: KezinShape.radiusMedium,
      ),
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing12,
          children: [
            if (image && cover != null)
              ClipRRect(
                borderRadius: KezinShape.radiusSmall,
                child: SizedBox(
                  height: KezinSize.attachmentCardCover,
                  child: cover,
                ),
              ),
            Row(
              spacing: KezinSpacing.spacing12,
              children: [
                KezinIcon(image ? KezinIcons.image : KezinIcons.info),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: KezinSpacing.spacing4,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      if (details != null)
                        Semantics(
                          liveRegion: status == KezinAttachmentStatus.uploading,
                          child: Text(
                            details,
                            style: text.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (showRemove)
                  KezinIconButton(
                    icon: KezinIcons.close,
                    semanticLabel: removeLabel,
                    onPressed: onRemove,
                    type: KezinButtonType.text,
                  ),
              ],
            ),
            if (status == KezinAttachmentStatus.uploading)
              KezinProgress(
                value: progress,
                valueLabel: progressLabel,
                semanticLabel: name,
              ),
            if (status == KezinAttachmentStatus.error) ...[
              if (errorMessage != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    errorMessage,
                    style: text.bodySmall?.copyWith(color: colors.error),
                  ),
                ),
              if (retryLabel != null)
                KezinButton(
                  label: retryLabel,
                  onPressed: onRetry,
                  type: KezinButtonType.text,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
