import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_upload.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The photos of the event (BRQ-04 R7, A17): up to 5, each with a mandatory
/// description (alt text); the first is the cover.
///
/// The photos sit in one horizontally scrolling row of square thumbnails,
/// followed by a tile per upload in flight and the add tile while fewer
/// than 5 are there. Tapping a thumbnail selects it; the description field
/// and the move and remove actions of the selected photo show below the
/// row. A thumbnail whose description is missing (after Publish) or too
/// long shows the error state; Publish selects the first such photo. A
/// refused upload shows its reason under the row until dismissed.
class EventEditorPhotosSection extends StatefulWidget {
  const EventEditorPhotosSection({
    required this.photos,
    required this.uploads,
    required this.showAllIssues,
    required this.onChanged,
    required this.onAdd,
    required this.onDismissUpload,
    super.key,
  });

  final List<DraftPhoto> photos;
  final List<PhotoUpload> uploads;

  /// Photos without a description show their error (after Publish).
  final bool showAllIssues;
  final ValueChanged<List<DraftPhoto>> onChanged;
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

  @override
  void initState() {
    super.initState();
    if (widget.showAllIssues) _selectFirstIssue();
  }

  @override
  void didUpdateWidget(EventEditorPhotosSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showAllIssues && !oldWidget.showAllIssues) _selectFirstIssue();
  }

  void _selectFirstIssue() {
    for (final photo in widget.photos) {
      if (_hasIssue(photo, showAllIssues: true)) {
        _selectedId = photo.mediaId;
        return;
      }
    }
  }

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
                    isCover: index == 0,
                    selected: index == selectedIndex,
                    hasIssue: _hasIssue(
                      photo,
                      showAllIssues: widget.showAllIssues,
                    ),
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
        if (photos.isNotEmpty)
          EventEditorPhotoDetails(
            key: ValueKey(photos[selectedIndex].mediaId),
            photo: photos[selectedIndex],
            showAllIssues: widget.showAllIssues,
            onAltChanged: (value) => widget.onChanged([
              for (final (i, item) in photos.indexed)
                if (i == selectedIndex) item.withAltText(value) else item,
            ]),
            onMoveLeft: selectedIndex == 0
                ? null
                : () => _move(selectedIndex, -1),
            onMoveRight: selectedIndex == photos.length - 1
                ? null
                : () => _move(selectedIndex, 1),
            onRemove: () => _remove(selectedIndex),
          ),
      ],
    );
  }

  static bool _hasIssue(DraftPhoto photo, {required bool showAllIssues}) =>
      photo.altText.length > EventDraftRules.altTextMax ||
      (showAllIssues && photo.altText.trim().isEmpty);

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

/// A square photo thumbnail of the row: the cover label on the first, an
/// outline in `Primary` when selected and in `Error` (with the error icon)
/// when its description is missing or too long.
class EventEditorPhotoThumbnail extends StatelessWidget {
  const EventEditorPhotoThumbnail({
    required this.photo,
    required this.isCover,
    required this.selected,
    required this.hasIssue,
    required this.fallbackLabel,
    required this.onTap,
    super.key,
  });

  final DraftPhoto photo;
  final bool isCover;
  final bool selected;
  final bool hasIssue;

  /// Names a thumbnail whose photo has no description yet.
  final String fallbackLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final alt = photo.altText.trim();
    final outline = hasIssue
        ? scheme.error
        : selected
        ? scheme.primary
        : null;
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
              if (hasIssue)
                PositionedDirectional(
                  top: KezinSpacing.spacing8,
                  end: KezinSpacing.spacing8,
                  child: ExcludeSemantics(
                    child: KezinIcon(KezinIcons.error, color: scheme.error),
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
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
    );
  }
}

/// The description field and the actions of the selected photo.
class EventEditorPhotoDetails extends StatefulWidget {
  const EventEditorPhotoDetails({
    required this.photo,
    required this.showAllIssues,
    required this.onAltChanged,
    required this.onMoveLeft,
    required this.onMoveRight,
    required this.onRemove,
    super.key,
  });

  final DraftPhoto photo;
  final bool showAllIssues;
  final ValueChanged<String> onAltChanged;
  final VoidCallback? onMoveLeft;
  final VoidCallback? onMoveRight;
  final VoidCallback onRemove;

  @override
  State<EventEditorPhotoDetails> createState() =>
      _EventEditorPhotoDetailsState();
}

class _EventEditorPhotoDetailsState extends State<EventEditorPhotoDetails> {
  late final TextEditingController _alt = TextEditingController(
    text: widget.photo.altText,
  );

  @override
  void dispose() {
    _alt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final alt = widget.photo.altText;
    final error = alt.length > EventDraftRules.altTextMax
        ? l10n.eventEditorErrorLength(1, EventDraftRules.altTextMax)
        : (widget.showAllIssues && alt.trim().isEmpty)
        ? l10n.eventEditorErrorPhotoAlt
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing8,
      children: [
        KezinTextField(
          label: l10n.eventEditorPhotoAltLabel,
          controller: _alt,
          required: true,
          helperText: l10n.eventEditorPhotoAltHelper,
          errorText: error,
          onChanged: widget.onAltChanged,
        ),
        Row(
          spacing: KezinSpacing.spacing8,
          children: [
            KezinIconButton(
              icon: KezinIcons.arrowBack,
              semanticLabel: l10n.eventEditorPhotoMoveLeft,
              type: KezinButtonType.outlined,
              onPressed: widget.onMoveLeft,
            ),
            KezinIconButton(
              icon: KezinIcons.arrowForward,
              semanticLabel: l10n.eventEditorPhotoMoveRight,
              type: KezinButtonType.outlined,
              onPressed: widget.onMoveRight,
            ),
            KezinIconButton(
              icon: KezinIcons.trash,
              semanticLabel: l10n.eventEditorPhotoRemove,
              type: KezinButtonType.outlined,
              onPressed: widget.onRemove,
            ),
          ],
        ),
      ],
    );
  }
}
