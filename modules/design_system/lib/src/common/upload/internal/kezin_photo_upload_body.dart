import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/containers/internal/kezin_finite_width.dart';
import 'package:design_system/src/common/feedback/kezin_progress.dart';
import 'package:design_system/src/common/upload/kezin_photo_upload_status.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icon.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// The photo field of `Mobile/PhotoUpload` and `Desktop/PhotoUpload`: both
/// Figma sets share the layer tree and bindings; only the default width and
/// the desktop drag-over outline differ. Documented on the public widgets.
class KezinPhotoUploadBody extends StatelessWidget {
  const KezinPhotoUploadBody({
    required this.label,
    required this.hint,
    required this.chooseLabel,
    required this.requirements,
    required this.status,
    required this.preview,
    required this.previewLabel,
    required this.filename,
    required this.statusText,
    required this.progress,
    required this.uploadLabel,
    required this.removeLabel,
    required this.cancelLabel,
    required this.onChoose,
    required this.onUpload,
    required this.onRemove,
    required this.onCancel,
    required this.enabled,
    required this.defaultWidth,
    this.dragOver = false,
    super.key,
  });

  final String label;
  final String hint;
  final String chooseLabel;
  final String requirements;
  final KezinPhotoUploadStatus status;
  final ImageProvider? preview;
  final String? previewLabel;
  final String? filename;
  final String? statusText;
  final double? progress;
  final String? uploadLabel;
  final String? removeLabel;
  final String? cancelLabel;
  final VoidCallback? onChoose;
  final VoidCallback? onUpload;
  final VoidCallback? onRemove;
  final VoidCallback? onCancel;
  final bool enabled;

  /// Width used inside an unbounded row: 408 mobile, 560 desktop.
  final double defaultWidth;

  /// Desktop drag-over: the preview is outlined 2 dp `Primary`.
  final bool dragOver;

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
            dragOver: dragOver && enabled,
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
      fallback: defaultWidth,
      child: body,
    );
  }
}

/// The 184 high preview box: [prompt] when empty, otherwise [image]
/// covering it (an image named [imageLabel]), or the `Image` icon while
/// there is none or it fails. [fade] dims the fill and the picture;
/// [dragOver] outlines the box 2 dp `Primary`.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.image,
    required this.imageLabel,
    required this.fade,
    required this.dragOver,
    required this.prompt,
  });

  final ImageProvider? image;
  final String imageLabel;
  final double fade;
  final bool dragOver;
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
        child: DecoratedBox(
          // Desktop drag-over: drawn over the photo, inside the box.
          position: DecorationPosition.foreground,
          decoration: dragOver
              ? ShapeDecoration(
                  shape: KezinShape.shapeMedium.copyWith(
                    side: context.kezinElevations.focusIndicator.copyWith(
                      color: colors.primary,
                    ),
                  ),
                )
              : const BoxDecoration(),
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
