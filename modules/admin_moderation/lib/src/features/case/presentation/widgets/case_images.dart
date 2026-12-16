import 'package:admin_moderation/src/common/presentation/widgets/moderation_readable_width.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Images of a case from their signed URLs, never public ones (BRQ-11 R10):
/// a grid that opens the image viewer at the tapped one.
class CaseImages extends StatelessWidget {
  const CaseImages({
    required this.images,
    required this.viewerTitle,
    super.key,
  });

  final List<CaseImage> images;

  /// The title of the image viewer.
  final String viewerTitle;

  @override
  Widget build(BuildContext context) {
    final photos = [
      for (final image in images)
        if (resolveMediaImage(image.url) case final provider?)
          KezinGalleryImage(image: provider, alt: image.altText),
    ];
    return ModerationReadableWidth(
      child: KezinGallery(
        images: photos,
        onImageTap: (index) => KezinImageViewer.show(
          context,
          errorIllustration: StatusIllustration.serverError,
          images: photos,
          title: viewerTitle,
          initialIndex: index,
        ),
      ),
    );
  }
}
