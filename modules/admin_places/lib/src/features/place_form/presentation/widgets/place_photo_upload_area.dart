import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_photo_upload/place_photo_upload_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/extensions/place_form_labels_x.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_photo_drop_zone.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The area in which a photo is added: choose a file or drop one on it
/// (`KezinDesktopPhotoUpload`: `onChoose` and `dragOver`). While the upload
/// runs it shows the progress; when it fails it shows why, with "Try again"
/// for the same file (BRQ-13 S6 step 1; D-24; UX-DR7).
class PlacePhotoUploadArea extends StatelessWidget {
  const PlacePhotoUploadArea({required this.photoCount, super.key});

  /// How many photos the place has.
  final int photoCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PlacePhotoUploadBloc>();
    final state = context.watch<PlacePhotoUploadBloc>().state;
    final failure = state.failure;
    final status = state.status.isLoading
        ? KezinPhotoUploadStatus.uploading
        : failure != null
        ? KezinPhotoUploadStatus.error
        : KezinPhotoUploadStatus.empty;
    return PlacePhotoDropZone(
      onDrop: (file) => bloc.add(
        PlacePhotoFileDroppedEvent(file: file, photoCount: photoCount),
      ),
      builder: (context, {required dragOver}) => KezinDesktopPhotoUpload(
        label: l10n.placeFormPhotoUploadLabel,
        hint: l10n.placeFormPhotoUploadHint,
        chooseLabel: l10n.placeFormPhotoChoose,
        requirements: l10n.placeFormPhotoRequirements,
        status: status,
        filename: state.filename,
        statusText: switch (status) {
          KezinPhotoUploadStatus.uploading => l10n.placeFormPhotoUploading,
          KezinPhotoUploadStatus.error => failure?.placeFormMessage(l10n),
          _ => null,
        },
        uploadLabel: l10n.placeFormPhotoRetry,
        removeLabel: l10n.placeFormPhotoDismiss,
        dragOver: dragOver,
        onChoose: () =>
            bloc.add(PlacePhotoChooseRequestedEvent(photoCount: photoCount)),
        onUpload: () =>
            bloc.add(PlacePhotoRetriedEvent(photoCount: photoCount)),
        onRemove: () => bloc.add(const PlacePhotoDismissedEvent()),
      ),
    );
  }
}
