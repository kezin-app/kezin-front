import 'package:design_system/src/actions/kezin_button.dart';
import 'package:design_system/src/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/feedback/kezin_progress.dart';
import 'package:design_system/src/icons/kezin_icon.dart';
import 'package:design_system/src/icons/kezin_icons.dart';
import 'package:design_system/src/tokens/kezin_shape.dart';
import 'package:design_system/src/tokens/kezin_size.dart';
import 'package:design_system/src/tokens/kezin_spacing.dart';
import 'package:design_system/src/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Status` of `Mobile/PhotoUpload`.
enum KezinPhotoUploadStatus {
  /// Nothing chosen: the add prompt with the choose button.
  empty,

  /// A photo is chosen and waits for upload: Upload and Remove.
  selected,

  /// Uploading: progress and Cancel.
  uploading,

  /// Uploaded: Remove.
  uploaded,

  /// The upload failed: the status in `Error`, Upload (again) and Remove.
  error,
}

/// `Mobile/PhotoUpload` of page `03 — Base · Mobile`: one photo field with
/// its upload states.
///
/// Fills its parent's width (408 inside an unbounded row) and hugs its
/// height: padding 16, gap 12, Corner/Large on `Surface Container Low`;
/// the [label] (`title/medium`), a 184 high Corner/Medium preview on
/// `Surface Container Highest`, then per [status]:
/// - Empty: the preview holds the `Add` icon, the [hint] and an Outlined
///   [chooseLabel] button calling [onChoose]; [requirements] below.
/// - Other statuses: the [preview] image covers the box (the `Image` icon
///   while it is null or fails), then [filename], [statusText] (`Error`
///   on error) and [requirements]; Selected and Error add a Primary
///   [uploadLabel] button ([onUpload]) and a Text [removeLabel] button
///   ([onRemove]); Uploading a linear progress ([progress], null is
///   indeterminate) and a Text [cancelLabel] button ([onCancel]);
///   Uploaded the Remove button.
///
/// The design system never picks or uploads files: the screen opens its
/// picker in [onChoose] and reports the state back through [status],
/// [preview], [filename], [statusText] and [progress]. A button shows when
/// its label is given; a null callback disables it. With [enabled] false
/// (Figma `Availability=Disabled`) the fills and texts are drawn at 38 %
/// and every button takes its own disabled style (not dimmed twice). The
/// status line is the one live announcement (the progress is named by
/// [label]); the preview image is named by [previewLabel].
class KezinPhotoUpload extends StatelessWidget {
  const KezinPhotoUpload({
    required this.label,
    required this.hint,
    required this.chooseLabel,
    required this.requirements,
    this.status = KezinPhotoUploadStatus.empty,
    this.preview,
    this.previewLabel,
    this.filename,
    this.statusText,
    this.progress,
    this.uploadLabel,
    this.removeLabel,
    this.cancelLabel,
    this.onChoose,
    this.onUpload,
    this.onRemove,
    this.onCancel,
    this.enabled = true,
    super.key,
  }) : assert(
         progress == null || (progress >= 0 && progress <= 1),
         'progress runs from 0 to 1',
       );

  /// Figma `Label`.
  final String label;

  /// Figma `Title`: the prompt inside the empty preview.
  final String hint;

  /// Label of the choose button of the empty preview.
  final String chooseLabel;

  /// Figma `Requirements`, for example «JPG, PNG · до 10 МБ».
  final String requirements;

  /// Figma `Status`.
  final KezinPhotoUploadStatus status;

  /// The chosen or uploaded photo; the caller picks the provider.
  final ImageProvider? preview;

  /// Accessible name of the [preview] image; defaults to [filename], then
  /// [label].
  final String? previewLabel;

  /// Figma `Filename`.
  final String? filename;

  /// Figma `Selected Text`, `Uploading Text`, `Uploaded Text` or
  /// `Error Message`: the line for the current [status].
  final String? statusText;

  /// Upload progress from 0 to 1 while uploading; null is indeterminate.
  final double? progress;

  final String? uploadLabel;
  final String? removeLabel;
  final String? cancelLabel;

  final VoidCallback? onChoose;
  final VoidCallback? onUpload;
  final VoidCallback? onRemove;
  final VoidCallback? onCancel;

  /// False is Figma `Availability=Disabled`.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.kezinColors;
    final text = context.kezinText;
    final empty = status == KezinPhotoUploadStatus.empty;
    final filename = this.filename;
    final statusText = this.statusText;
    final uploadLabel = this.uploadLabel;
    final removeLabel = this.removeLabel;
    final cancelLabel = this.cancelLabel;
    final canUpload =
        status == KezinPhotoUploadStatus.selected ||
        status == KezinPhotoUploadStatus.error;
    final canRemove = canUpload || status == KezinPhotoUploadStatus.uploaded;
    final uploading = status == KezinPhotoUploadStatus.uploading;
    VoidCallback? live(VoidCallback? callback) => enabled ? callback : null;
    // Disabled: fills and non-button content at 38 %; buttons draw their
    // own disabled style, so nothing is dimmed twice.
    final fade = enabled ? KezinState.opaque : KezinState.disabledContent;

    final body = Container(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(
          alpha: colors.surfaceContainerLow.a * fade,
        ),
        borderRadius: KezinShape.radiusLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          Opacity(
            opacity: fade,
            child: Text(
              label,
              style: text.titleMedium?.copyWith(color: colors.onSurface),
            ),
          ),
          _Preview(
            image: empty ? null : preview,
            imageLabel: previewLabel ?? filename ?? label,
            fade: fade,
            prompt: empty
                ? _EmptyPrompt(
                    hint: hint,
                    chooseLabel: chooseLabel,
                    onChoose: live(onChoose),
                    fade: fade,
                  )
                : null,
          ),
          if (!empty && filename != null)
            Opacity(
              opacity: fade,
              child: Text(
                filename,
                style: text.bodyMedium?.copyWith(color: colors.onSurface),
              ),
            ),
          if (!empty && statusText != null)
            Opacity(
              opacity: fade,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  statusText,
                  style: text.bodySmall?.copyWith(
                    color: status == KezinPhotoUploadStatus.error
                        ? colors.error
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          Opacity(
            opacity: fade,
            child: Text(
              requirements,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          // Named by the field label: the status line above is the one
          // announcement of the state.
          if (uploading)
            Opacity(
              opacity: fade,
              child: KezinProgress(value: progress, semanticLabel: label),
            ),
          if (canUpload && uploadLabel != null)
            KezinButton(label: uploadLabel, onPressed: live(onUpload)),
          if (uploading && cancelLabel != null)
            KezinButton(
              label: cancelLabel,
              type: KezinButtonType.text,
              onPressed: live(onCancel),
            ),
          if (canRemove && removeLabel != null)
            KezinButton(
              label: removeLabel,
              type: KezinButtonType.text,
              onPressed: live(onRemove),
            ),
        ],
      ),
    );

    return KezinFiniteWidth(
      fallback: KezinSize.scaffoldDefaultWidth,
      child: body,
    );
  }
}

/// The 184 high preview box: [prompt] when empty, otherwise [image]
/// covering it (an image named [imageLabel]), or the `Image` icon while
/// there is none or it fails. [fade] dims the fill and the picture.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.image,
    required this.imageLabel,
    required this.fade,
    required this.prompt,
  });

  final ImageProvider? image;
  final String imageLabel;
  final double fade;
  final Widget? prompt;

  @override
  Widget build(BuildContext context) {
    final colors = context.kezinColors;
    final image = this.image;
    final prompt = this.prompt;
    const placeholder = Center(child: KezinIcon(KezinIcons.image));
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: KezinSize.photoUploadPreview,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(
            alpha: colors.surfaceContainerHighest.a * fade,
          ),
          borderRadius: KezinShape.radiusMedium,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: colors.onSurfaceVariant),
          child:
              prompt ??
              Opacity(
                opacity: fade,
                child: SizedBox(
                  height: KezinSize.photoUploadPreview,
                  child: image == null
                      ? placeholder
                      : Semantics(
                          image: true,
                          label: imageLabel,
                          child: ClipRRect(
                            borderRadius: KezinShape.radiusMedium,
                            child: Image(
                              image: image,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                              errorBuilder: (context, error, stackTrace) =>
                                  placeholder,
                            ),
                          ),
                        ),
                ),
              ),
        ),
      ),
    );
  }
}

/// Figma Empty preview: `Add` 24, the hint and the choose button, gap 8,
/// centred.
class _EmptyPrompt extends StatelessWidget {
  const _EmptyPrompt({
    required this.hint,
    required this.chooseLabel,
    required this.onChoose,
    required this.fade,
  });

  final String hint;
  final String chooseLabel;
  final VoidCallback? onChoose;
  final double fade;

  @override
  Widget build(BuildContext context) {
    final colors = context.kezinColors;
    return Padding(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: KezinSpacing.spacing8,
        children: [
          Opacity(opacity: fade, child: const KezinIcon(KezinIcons.add)),
          Opacity(
            opacity: fade,
            child: Text(
              hint,
              textAlign: TextAlign.center,
              style: context.kezinText.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          KezinButton(
            label: chooseLabel,
            type: KezinButtonType.outlined,
            expand: false,
            onPressed: onChoose,
          ),
        ],
      ),
    );
  }
}
