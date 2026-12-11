import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_issue.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_photo_upload/place_photo_upload_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:admin_places/src/features/place_form/presentation/extensions/place_form_labels_x.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_grid.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_photo_row.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_photo_upload_area.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The photos of a place (BRQ-13 S6 step 1; D-13, D-24): up to 10, the first
/// is the cover, each with alt text in Russian, Kazakh and English. Photos are
/// added through the upload area, ordered with the move buttons (keyboard) or
/// by dragging the handle (pointer), and removed.
class PlacePhotosEditor extends StatelessWidget {
  const PlacePhotosEditor({
    required this.controller,
    required this.availability,
    required this.issues,
    super.key,
  });

  final PlaceFormController controller;
  final KezinFieldAvailability availability;
  final List<PlaceFormIssue> issues;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final photos = controller.photos;
    final editable = availability == KezinFieldAvailability.enabled;
    final full = photos.length >= PlaceFormRules.maxPhotos;
    return BlocListener<PlacePhotoUploadBloc, PlacePhotoUploadState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.uploaded != null,
      listener: (context, state) {
        final photo = state.uploaded;
        if (photo == null) return;
        controller.addPhoto(photo);
        context.read<PlacePhotoUploadBloc>().add(
          const PlacePhotoDismissedEvent(),
        );
      },
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.placeFormSectionPhotos,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing16,
          children: [
            Text(
              l10n.placeFormPhotosHelper,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (photos.isNotEmpty)
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: photos.length,
                onReorderItem: controller.movePhoto,
                itemBuilder: (context, index) {
                  final photo = photos[index];
                  return Padding(
                    key: ValueKey(photo.mediaId),
                    padding: const EdgeInsets.only(
                      bottom: KezinSpacing.spacing24,
                    ),
                    child: PlacePhotoRow(
                      photo: photo,
                      index: index,
                      count: photos.length,
                      availability: availability,
                      altError: issues.refusesAltText(index)
                          ? l10n.placeFormPhotoAltMissing
                          : null,
                      dragHandle: editable
                          ? ReorderableDragStartListener(
                              index: index,
                              child: Semantics(
                                label: l10n.placeFormPhotoDrag(index + 1),
                                child: const MouseRegion(
                                  cursor: SystemMouseCursors.grab,
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      top: KezinSpacing.spacing8,
                                    ),
                                    child: KezinIcon(KezinIcons.menu),
                                  ),
                                ),
                              ),
                            )
                          : null,
                      onMove: (to) => controller.movePhoto(index, to),
                      onRemove: () => controller.removePhoto(index),
                    ),
                  );
                },
              ),
            if (issues.textOf(PlaceFormField.photos, l10n) case final error?)
              Text(
                error,
                style: text.bodySmall?.copyWith(color: scheme.error),
              ),
            if (editable && !full)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: PlaceFormGrid.twoColumns,
                  ),
                  child: PlacePhotoUploadArea(photoCount: photos.length),
                ),
              )
            else if (editable)
              Text(
                l10n.placeFormPhotosFull,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
