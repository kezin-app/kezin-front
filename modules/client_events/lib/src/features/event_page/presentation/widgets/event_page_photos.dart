import 'dart:async';

import 'package:client_events/src/features/event_page/domain/entities/event_image.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_media.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The photos of the event, the first being the cover, in a carousel; a
/// tap opens a photo full screen. Photos that cannot be resolved are left
/// out; no photos show nothing.
class EventPagePhotos extends StatelessWidget {
  const EventPagePhotos({required this.photos, required this.title, super.key});

  final List<EventImage> photos;

  /// Names the full screen viewer.
  final String title;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final images = <KezinGalleryImage>[];
    for (final photo in photos) {
      final provider = eventImageProvider(context, photo, logicalWidth: width);
      if (provider != null) {
        images.add(KezinGalleryImage(image: provider, alt: photo.altText));
      }
    }
    if (images.isEmpty) return const SizedBox.shrink();
    return KezinGallery(
      images: images,
      layout: KezinGalleryLayout.carousel,
      onImageTap: (index) => unawaited(
        KezinImageViewer.show(
          context,
          title: title,
          images: images,
          initialIndex: index,
        ),
      ),
    );
  }
}
