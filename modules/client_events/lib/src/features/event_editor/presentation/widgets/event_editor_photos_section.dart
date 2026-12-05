import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_upload.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The photos of the event (BRQ-04 R7): up to 5, the first is the cover,
/// and one optional description (alt text) for all of them (founder
/// decision 2026-12-05, replaces the per-photo description of A17).
///
/// The photos sit in one horizontally scrolling row of square thumbnails,
/// followed by a tile per upload in flight and the add tile while fewer
/// than 5 are there. Tapping a thumbnail selects it; the move and remove
/// actions of the selected photo show below the row, then the description
/// field of the photos. A refused upload shows its reason under the row
/// until dismissed.
class EventEditorPhotosSection extends StatefulWidget {
  const EventEditorPhotosSection({
    required this.photos,
    required this.altText,
    required this.uploads,
    required this.onChanged,
    required this.onAltTextChanged,
    required this.onAdd,
    required this.onDismissUpload,
    this.altTextError,
    super.key,
  });

  final List<DraftPhoto> photos;

  /// The one description of all [photos].
  final String altText;
  final List<PhotoUpload> uploads;

  /// The error of the description (too long), or null.
  final String? altTextError;
  final ValueChanged<List<DraftPhoto>> onChanged;
  final ValueChanged<String> onAltTextChanged;
  final VoidCallback onAdd;
  final ValueChanged<String> onDismissUpload;

  @override
  State<EventEditorPhotosSection> createState() =>
      _EventEditorPhotosSectionState();
}

class _EventEditorPhotosSectionState extends State<EventEditorPhotosSection> {
  /// The media id of the selected photo; null (or an id no longer in the
  /// list) falls back to the first photo.
  String? _selectedId;

  int get _selectedIndex {
    final index = widget.photos.indexWhere((p) => p.mediaId == _selectedId);
    return index < 0 ? 0 : index;
  }

  void _move(int index, int delta) {
    final list = [...widget.photos];
    final photo = list.removeAt(index);
    list.insert(index + delta, photo);
    setState(() => _selectedId = photo.mediaId);
    widget.onChanged(list);
  }

  void _remove(int index) {
    final list = [...widget.photos]..removeAt(index);
    // The photo that takes the removed one's place is selected, or the new
    // last one when the last was removed.
    setState(
      () => _selectedId = list.isEmpty
          ? null
          : list[index.clamp(0, list.length - 1)].mediaId,
    );
    widget.onChanged(list);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photos = widget.photos;
    final inFlight = [
      for (final upload in widget.uploads)
        if (upload.refusal == null) upload,
    ];
    final refused = [
      for (final upload in widget.uploads)
        if (upload.refusal != null) upload,
    ];
    final canAdd =
        photos.length + widget.uploads.length < EventDraftRules.photoMax;
    final selectedIndex = _selectedIndex;
    final alt = widget.altText.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing12,
      children: [
        Text(l10n.eventEditorPhotosLabel, style: context.kezinText.labelLarge),
        Text(l10n.eventEditorPhotosHint, style: context.kezinText.bodySmall),
        SizedBox(
          height: KezinSize.galleryGridTile,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing8,
              children: [
                for (final (index, photo) in photos.indexed)
                  EventEditorPhotoThumbnail(
                    key: ValueKey(photo.mediaId),
                    photo: photo,
                    alt: alt,
                    isCover: index == 0,
                    selected: index == selectedIndex,
                    fallbackLabel: l10n.eventEditorPhotoPosition(
                      index + 1,
                      photos.length,
                    ),
                    onTap: () => setState(() => _selectedId = photo.mediaId),
                  ),
                for (final upload in inFlight)
                  EventEditorPhotoUploadTile(
                    key: ValueKey(upload.localId),
                    label: l10n.eventEditorPhotoUploading(upload.filename),
                  ),
                if (canAdd) EventEditorPhotoAddTile(onTap: widget.onAdd),
              ],
            ),
          ),
        ),
        for (final upload in refused)
          KezinCallout(
            key: ValueKey(upload.localId),
            title: _refusalText(context, upload),
            primaryActionLabel: l10n.eventEditorPhotoDismiss,
            onPrimaryAction: () => widget.onDismissUpload(upload.localId),
          ),
        if (photos.isNotEmpty) ...[
          EventEditorPhotoActions(
            onMoveLeft: selectedIndex == 0
                ? null
                : () => _move(selectedIndex, -1),
            onMoveRight: selectedIndex == photos.length - 1
                ? null
                : () => _move(selectedIndex, 1),
            onRemove: () => _remove(selectedIndex),
          ),
          EventEditorPhotosAltField(
            value: widget.altText,
            errorText: widget.altTextError,
            onChanged: widget.onAltTextChanged,
          ),
        ],
      ],
    );
  }

  static String _refusalText(BuildContext context, PhotoUpload upload) {
    final l10n = context.l10n;
    final name = upload.filename;
    return switch (upload.refusal) {
      null => l10n.eventEditorPhotoUploading(name),
      PhotoRefusal.tooLarge => l10n.eventEditorPhotoTooLarge(name),
      PhotoRefusal.unsupportedFormat => l10n.eventEditorPhotoUnsupported(name),
      PhotoRefusal.unreadable => l10n.eventEditorPhotoUnreadable(name),
      PhotoRefusal.failed => l10n.eventEditorPhotoFailed(name),
    };
  }
}

/// A square photo thumbnail of the row: the cover label on the first and an
/// outline in `Primary` when selected.
class EventEditorPhotoThumbnail extends StatelessWidget {
  const EventEditorPhotoThumbnail({
    required this.photo,
    required this.alt,
    required this.isCover,
    required this.selected,
    required this.fallbackLabel,
    required this.onTap,
    super.key,
  });

  final DraftPhoto photo;

  /// The shared description of the photos, trimmed; empty when none.
  final String alt;
  final bool isCover;
  final bool selected;

  /// Names a thumbnail whose photo has no description yet.
  final String fallbackLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final outline = selected ? scheme.primary : null;
    return Semantics(
      label: alt.isEmpty ? fallbackLabel : null,
      child: KezinPressable(
        onPressed: onTap,
        selected: selected,
        shape: KezinShape.shapeMedium,
        padding: EdgeInsets.zero,
        child: AspectRatio(
          aspectRatio: KezinImageRatio.square.value,
          child: Stack(
            fit: StackFit.expand,
            children: [
              KezinImage(
                image: placeImage(
                  context,
                  photo.url,
                  logicalWidth: KezinSize.galleryGridTile,
                ),
                alt: alt.isEmpty ? null : alt,
              ),
              if (outline != null)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: KezinShape.shapeMedium.copyWith(
                        side: BorderSide(
                          color: outline,
                          width: KezinFocus.width,
                        ),
                      ),
                    ),
                  ),
                ),
              if (isCover)
                PositionedDirectional(
                  start: KezinSpacing.spacing8,
                  bottom: KezinSpacing.spacing8,
                  child: KezinStatusLabel(
                    label: context.l10n.eventEditorPhotoCover,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A square tile for a photo that is still uploading: the progress ring
/// on `Surface Container High`, announced as "Uploading" and the file name.
class EventEditorPhotoUploadTile extends StatelessWidget {
  const EventEditorPhotoUploadTile({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: KezinImageRatio.square.value,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: context.kezinColors.surfaceContainerHigh,
        shape: KezinShape.shapeMedium,
      ),
      child: Center(
        child: KezinProgress(
          type: KezinProgressType.circular,
          semanticLabel: label,
        ),
      ),
    ),
  );
}

/// The square tile that opens the photo picker.
class EventEditorPhotoAddTile extends StatelessWidget {
  const EventEditorPhotoAddTile({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return KezinPressable(
      onPressed: onTap,
      shape: KezinShape.shapeMedium,
      padding: EdgeInsets.zero,
      child: AspectRatio(
        aspectRatio: KezinImageRatio.square.value,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerHigh,
            shape: KezinShape.shapeMedium,
          ),
          child: Padding(
            padding: const EdgeInsets.all(KezinSpacing.spacing8),
            // The tile stays square: at the largest text sizes the content
            // scales down to fit instead of overflowing.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: KezinSpacing.spacing8,
                children: [
                  KezinIcon(KezinIcons.add, color: scheme.onSurfaceVariant),
                  Text(
                    context.l10n.eventEditorPhotosAdd,
                    textAlign: TextAlign.center,
                    style: context.kezinText.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The move and remove actions of the selected photo.
class EventEditorPhotoActions extends StatelessWidget {
  const EventEditorPhotoActions({
    required this.onMoveLeft,
    required this.onMoveRight,
    required this.onRemove,
    super.key,
  });

  final VoidCallback? onMoveLeft;
  final VoidCallback? onMoveRight;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      spacing: KezinSpacing.spacing8,
      children: [
        KezinIconButton(
          icon: KezinIcons.arrowBack,
          semanticLabel: l10n.eventEditorPhotoMoveLeft,
          type: KezinButtonType.outlined,
          onPressed: onMoveLeft,
        ),
        KezinIconButton(
          icon: KezinIcons.arrowForward,
          semanticLabel: l10n.eventEditorPhotoMoveRight,
          type: KezinButtonType.outlined,
          onPressed: onMoveRight,
        ),
        KezinIconButton(
          icon: KezinIcons.trash,
          semanticLabel: l10n.eventEditorPhotoRemove,
          type: KezinButtonType.outlined,
          onPressed: onRemove,
        ),
      ],
    );
  }
}

/// The one optional description of all photos of the event.
class EventEditorPhotosAltField extends StatefulWidget {
  const EventEditorPhotosAltField({
    required this.value,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String value;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  State<EventEditorPhotosAltField> createState() =>
      _EventEditorPhotosAltFieldState();
}

class _EventEditorPhotosAltFieldState extends State<EventEditorPhotosAltField> {
  late final TextEditingController _alt = TextEditingController(
    text: widget.value,
  );

  @override
  void dispose() {
    _alt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinTextField(
      label: l10n.eventEditorPhotosAltLabel,
      controller: _alt,
      helperText: l10n.eventEditorPhotosAltHelper,
      errorText: widget.errorText,
      onChanged: widget.onChanged,
    );
  }
}
