import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_upload.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The photos of the event (BRQ-04 R7, A17): up to 5, each with a mandatory
/// description (alt text); the first is the cover. Photos can be moved and
/// removed; a refused photo shows its reason until dismissed.
class EventEditorPhotosSection extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canAdd = photos.length + uploads.length < EventDraftRules.photoMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(l10n.eventEditorPhotosLabel, style: context.kezinText.labelLarge),
        Text(l10n.eventEditorPhotosHint, style: context.kezinText.bodySmall),
        for (final (index, photo) in photos.indexed)
          EventEditorPhotoRow(
            key: ValueKey(photo.mediaId),
            photo: photo,
            isCover: index == 0,
            showAllIssues: showAllIssues,
            onAltChanged: (value) => onChanged([
              for (final (i, item) in photos.indexed)
                if (i == index) item.withAltText(value) else item,
            ]),
            onMoveUp: index == 0 ? null : () => onChanged(_moved(index, -1)),
            onMoveDown: index == photos.length - 1
                ? null
                : () => onChanged(_moved(index, 1)),
            onRemove: () => onChanged([
              for (final (i, item) in photos.indexed)
                if (i != index) item,
            ]),
          ),
        for (final upload in uploads)
          KezinCallout(
            key: ValueKey(upload.localId),
            title: _uploadText(context, upload),
            primaryActionLabel: upload.refusal == null
                ? null
                : l10n.eventEditorPhotoDismiss,
            onPrimaryAction: upload.refusal == null
                ? null
                : () => onDismissUpload(upload.localId),
          ),
        if (canAdd)
          KezinButton(
            label: l10n.eventEditorPhotosAdd,
            type: KezinButtonType.secondary,
            leadingIcon: KezinIcons.image,
            onPressed: onAdd,
          ),
      ],
    );
  }

  List<DraftPhoto> _moved(int index, int delta) {
    final list = [...photos];
    final photo = list.removeAt(index);
    list.insert(index + delta, photo);
    return list;
  }

  static String _uploadText(BuildContext context, PhotoUpload upload) {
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

/// One photo with its description field and its actions.
class EventEditorPhotoRow extends StatefulWidget {
  const EventEditorPhotoRow({
    required this.photo,
    required this.isCover,
    required this.showAllIssues,
    required this.onAltChanged,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
    super.key,
  });

  final DraftPhoto photo;
  final bool isCover;
  final bool showAllIssues;
  final ValueChanged<String> onAltChanged;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback onRemove;

  @override
  State<EventEditorPhotoRow> createState() => _EventEditorPhotoRowState();
}

class _EventEditorPhotoRowState extends State<EventEditorPhotoRow> {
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
      spacing: 8,
      children: [
        KezinImage(
          ratio: KezinImageRatio.sixteenNine,
          image: placeImage(context, widget.photo.url, logicalWidth: 400),
          alt: alt.isEmpty ? null : alt,
        ),
        if (widget.isCover)
          Text(
            l10n.eventEditorPhotoCover,
            style: context.kezinTextEmphasized.labelMedium,
          ),
        KezinTextField(
          label: l10n.eventEditorPhotoAltLabel,
          controller: _alt,
          required: true,
          helperText: l10n.eventEditorPhotoAltHelper,
          errorText: error,
          onChanged: widget.onAltChanged,
        ),
        Row(
          spacing: 8,
          children: [
            KezinIconButton(
              icon: KezinIcons.expandLess,
              semanticLabel: l10n.eventEditorPhotoMoveUp,
              type: KezinButtonType.outlined,
              onPressed: widget.onMoveUp,
            ),
            KezinIconButton(
              icon: KezinIcons.expandMore,
              semanticLabel: l10n.eventEditorPhotoMoveDown,
              type: KezinButtonType.outlined,
              onPressed: widget.onMoveDown,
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
