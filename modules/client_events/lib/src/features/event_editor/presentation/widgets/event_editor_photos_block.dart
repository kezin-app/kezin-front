import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_photos.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_preview.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The photos of the event as its page shows them, in the editor (Figma
/// `Editor/Photos`): the photo upload prompt while there are none, the
/// gallery afterwards. Optional: it never counts as missing (BRQ-04 R20).
class EventEditorPhotosBlock extends StatelessWidget {
  const EventEditorPhotosBlock({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = context.select<EventEditorBloc, _PhotosOfDraft>(
      (bloc) => (
        photos: previewPhotos(bloc.state.draft),
        title: bloc.state.draft.title.trim(),
      ),
    );
    final filled = draft.photos.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        KezinSectionHeader(
          title: l10n.eventEditorPhotosLabel,
          actionLabel: filled ? l10n.eventEditorChange : l10n.eventEditorAdd,
          onAction: onOpen,
        ),
        if (filled)
          EventPagePhotos(
            photos: draft.photos,
            title: draft.title.isEmpty
                ? l10n.eventEditorPhotosLabel
                : draft.title,
          )
        else
          KezinPhotoUpload(
            label: l10n.eventEditorPhotosOptional,
            hint: l10n.eventEditorPhotosPrompt,
            chooseLabel: l10n.eventEditorPhotosChoose,
            requirements: l10n.eventEditorPhotosRequirements,
            onChoose: onOpen,
          ),
      ],
    );
  }
}

typedef _PhotosOfDraft = ({List<EventImage> photos, String title});
