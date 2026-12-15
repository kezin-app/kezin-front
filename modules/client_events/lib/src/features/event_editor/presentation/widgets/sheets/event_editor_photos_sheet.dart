import 'dart:async';

import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_upload.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_sheet_frame.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// «Фото» (Figma `Editor/Sheet/Photos`, BRQ-04 R7, A17): up to 5 photos as
/// compact rows, each with its own upload state, «Добавить фото» and the
/// one optional description of all photos. «Добавить фото» and a tap on a
/// photo open the «Фото встречи» menu; the first use of the camera or the
/// gallery explains the access before the device asks for it.
class EventEditorPhotosSheet extends StatefulWidget {
  const EventEditorPhotosSheet({super.key});

  @override
  State<EventEditorPhotosSheet> createState() => _EventEditorPhotosSheetState();
}

class _EventEditorPhotosSheetState extends State<EventEditorPhotosSheet> {
  late final TextEditingController _alt = TextEditingController(
    text: context.read<EventEditorBloc>().state.draft.photosAltText,
  );

  @override
  void dispose() {
    _alt.dispose();
    super.dispose();
  }

  EventEditorBloc get _bloc => context.read<EventEditorBloc>();

  void _remove(DraftPhoto photo) {
    final draft = _bloc.state.draft;
    _bloc.add(
      EventEditorEvent.changed(
        draft.copyWith(
          photos: [
            for (final item in draft.photos)
              if (item.mediaId != photo.mediaId) item,
          ],
        ),
      ),
    );
  }

  /// «Фото встречи»: where a new photo comes from and, on a photo, its
  /// removal.
  void _openMenu({DraftPhoto? photo}) {
    final l10n = context.l10n;
    final state = _bloc.state;
    final full =
        state.draft.photos.length + state.uploads.length >=
        EventDraftRules.photoMax;
    unawaited(
      KezinMenu.show(
        context,
        title: l10n.eventEditorPhotoMenuTitle,
        useRootNavigator: true,
        items: [
          KezinMenuItem(
            label: l10n.eventEditorPhotoTake,
            icon: KezinIcons.camera,
            enabled: !full,
            onSelected: () => _bloc.add(
              const EventEditorEvent.photosRequested(PhotoSource.camera),
            ),
          ),
          KezinMenuItem(
            label: l10n.eventEditorPhotoGallery,
            icon: KezinIcons.image,
            enabled: !full,
            onSelected: () => _bloc.add(
              const EventEditorEvent.photosRequested(PhotoSource.gallery),
            ),
          ),
          if (photo != null)
            KezinMenuItem(
              label: l10n.eventEditorPhotoDelete,
              icon: KezinIcons.trash,
              destructive: true,
              separated: true,
              onSelected: () => _remove(photo),
            ),
        ],
      ),
    );
  }

  /// Why the access is asked, before the device asks (Figma «Доступ к
  /// камере», «Доступ к фото»). «Не сейчас» changes nothing.
  Future<void> _explain(PhotoSource source) async {
    final l10n = context.l10n;
    final camera = source == PhotoSource.camera;
    final allowed = await KezinPermissionDialog.show(
      context,
      icon: camera ? KezinIcons.camera : KezinIcons.image,
      title: camera
          ? l10n.eventEditorCameraAccessTitle
          : l10n.eventEditorPhotosAccessTitle,
      description: camera
          ? l10n.eventEditorCameraAccessMessage
          : l10n.eventEditorPhotosAccessMessage,
      allowLabel: l10n.eventEditorAllow,
      notNowLabel: l10n.eventEditorNotNow,
    );
    if (!mounted) return;
    _bloc.add(
      allowed ?? false
          ? EventEditorEvent.photosRequested(source, explained: true)
          : const EventEditorEvent.photoAccessPromptClosed(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<EventEditorBloc, EventEditorState>(
      listenWhen: (previous, current) =>
          previous.photoAccessPrompt != current.photoAccessPrompt &&
          current.photoAccessPrompt != null,
      listener: (context, state) {
        final source = state.photoAccessPrompt;
        if (source != null) unawaited(_explain(source));
      },
      builder: (context, state) {
        final draft = state.draft;
        final denied = state.photoAccessDenied;
        final full =
            draft.photos.length + state.uploads.length >=
            EventDraftRules.photoMax;
        return EventEditorSheetFrame(
          block: EventEditorBlock.photos,
          title: l10n.eventEditorPhotosLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing16,
            children: [
              EventEditorSheetNote(l10n.eventEditorPhotosRequirements),
              if (denied != null)
                KezinBanner(
                  title: denied == PhotoSource.camera
                      ? l10n.eventEditorCameraDenied
                      : l10n.eventEditorPhotosDenied,
                  message: l10n.eventEditorAccessDeniedMessage,
                  tone: KezinBannerTone.warning,
                  primaryActionLabel: l10n.eventEditorOpenSettings,
                  onPrimaryAction: () =>
                      unawaited(launchUrl(Uri.parse('app-settings:'))),
                  onClose: () => _bloc.add(
                    const EventEditorEvent.photoAccessNoticeClosed(),
                  ),
                ),
              for (final (index, photo) in draft.photos.indexed)
                EventEditorPhotoRow(
                  key: ValueKey(photo.mediaId),
                  photo: photo,
                  index: index,
                  onTap: () => _openMenu(photo: photo),
                  onRemove: () => _remove(photo),
                ),
              for (final (index, upload) in state.uploads.indexed)
                EventEditorUploadRow(
                  key: ValueKey('upload-${upload.localId}'),
                  upload: upload,
                  index: draft.photos.length + index,
                  onRetry: () => _bloc.add(
                    EventEditorEvent.uploadRetried(upload.localId),
                  ),
                  onRemove: () => _bloc.add(
                    EventEditorEvent.uploadRemoved(upload.localId),
                  ),
                ),
              KezinButton(
                label: l10n.eventEditorPhotosAdd,
                type: KezinButtonType.outlined,
                onPressed: full ? null : _openMenu,
              ),
              KezinTextField(
                label: l10n.eventEditorPhotosAltLabel,
                controller: _alt,
                placeholder: l10n.eventEditorPhotosAltPlaceholder,
                helperText: l10n.eventEditorPhotosAltHelper,
                errorText: editorIssueText(
                  context,
                  state,
                  EventDraftField.photos,
                ),
                textCapitalization: TextCapitalization.sentences,
                onChanged: (value) => _bloc.add(
                  EventEditorEvent.changed(
                    _bloc.state.draft.copyWith(photosAltText: value),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One uploaded photo: its thumbnail, «Фото N» and, for a picked file, its
/// size. A tap opens the «Фото встречи» menu.
class EventEditorPhotoRow extends StatelessWidget {
  const EventEditorPhotoRow({
    required this.photo,
    required this.index,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final DraftPhoto photo;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = photo.sizeBytes;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: KezinAttachmentCard(
        name: l10n.eventEditorPhotoName(index + 1),
        type: KezinAttachmentType.image,
        cover: _PhotoThumbnail(NetworkImage(photo.url)),
        details: size == null
            ? null
            : l10n.eventEditorPhotoSize(
                NumberFormat(
                  '0.0',
                  Localizations.localeOf(context).toLanguageTag(),
                ).format(size / (1024 * 1024)),
              ),
        removeLabel: l10n.eventEditorPhotoRemove,
        onRemove: onRemove,
      ),
    );
  }
}

/// The picture over a photo row; the `Image` icon while it cannot be drawn.
/// Decorative: the row already names the photo.
class _PhotoThumbnail extends StatelessWidget {
  const _PhotoThumbnail(this.image);

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Image(
    image: image,
    width: double.infinity,
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    errorBuilder: (context, error, stackTrace) =>
        const Center(child: KezinIcon(KezinIcons.image)),
  );
}

/// One photo on its way up or refused, with its thumbnail and the reason; a
/// photo that only failed to upload can be tried again.
class EventEditorUploadRow extends StatelessWidget {
  const EventEditorUploadRow({
    required this.upload,
    required this.index,
    required this.onRetry,
    required this.onRemove,
    super.key,
  });

  final PhotoUpload upload;

  /// The place of the photo in the list, from 0.
  final int index;
  final VoidCallback onRetry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final refusal = upload.refusal;
    final name = l10n.eventEditorPhotoName(index + 1);
    final thumbnail = _PhotoThumbnail(
      MemoryImage(Uint8List.fromList(upload.file.bytes)),
    );
    if (refusal == null) {
      return KezinAttachmentCard(
        name: name,
        type: KezinAttachmentType.image,
        cover: thumbnail,
        details: l10n.eventEditorPhotoUploadingStatus,
        status: KezinAttachmentStatus.uploading,
        removeLabel: l10n.eventEditorPhotoRemove,
        onRemove: onRemove,
      );
    }
    return KezinAttachmentCard(
      name: name,
      type: KezinAttachmentType.image,
      cover: thumbnail,
      details: switch (refusal) {
        PhotoRefusal.tooLarge => l10n.eventEditorPhotoTooLarge,
        PhotoRefusal.unsupportedFormat => l10n.eventEditorPhotoUnsupported,
        PhotoRefusal.unreadable => l10n.eventEditorPhotoUnreadable,
        PhotoRefusal.failed => l10n.eventEditorPhotoFailedStatus,
      },
      status: KezinAttachmentStatus.error,
      errorMessage: l10n.eventEditorPhotoFailedMessage,
      // Only a failed upload can succeed with the same file.
      retryLabel: refusal == PhotoRefusal.failed
          ? l10n.eventEditLoadRetry
          : null,
      removeLabel: l10n.eventEditorPhotoRemove,
      onRetry: onRetry,
      onRemove: onRemove,
    );
  }
}
