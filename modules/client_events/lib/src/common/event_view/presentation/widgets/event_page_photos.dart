import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/presentation/helpers/event_media.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The photos of the event, the first being the cover, in a carousel; a
/// tap opens a photo full screen. Photos that cannot be resolved are left
/// out; no photos show nothing. With [reportable] the viewer offers "Report
/// photo" by path (BRQ-11 S5, R13); the event's own organizer never gets it
/// (A6), nor does the event editor.
class EventPagePhotos extends StatelessWidget {
  const EventPagePhotos({
    required this.photos,
    required this.title,
    this.reportable = false,
    super.key,
  });

  final List<EventImage> photos;

  /// Names the full screen viewer.
  final String title;
  final bool reportable;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final images = <KezinGalleryImage>[];
    final mediaIds = <String?>[];
    for (final photo in photos) {
      final provider = eventImageProvider(context, photo, logicalWidth: width);
      if (provider != null) {
        images.add(KezinGalleryImage(image: provider, alt: photo.altText));
        mediaIds.add(photo.mediaId);
      }
    }
    if (images.isEmpty) return const SizedBox.shrink();
    final router = context.router;
    final l10n = context.l10n;
    String? reportOf(int index) {
      final mediaId = mediaIds[index];
      if (!reportable || mediaId == null) return null;
      return ClientSafetyPaths.reportOf(
        kind: ReportTargetKind.photo.name,
        targetId: mediaId,
        subject: title,
      );
    }

    final anyReportable = mediaIds.indexed.any((e) => reportOf(e.$1) != null);
    return KezinGallery(
      images: images,
      layout: KezinGalleryLayout.carousel,
      onImageTap: (index) => unawaited(
        KezinImageViewer.show(
          context,
          title: title,
          errorIllustration: StatusIllustration.serverError,
          images: images,
          initialIndex: index,
          moreLabel: anyReportable ? l10n.eventPageMenu : null,
          onMore: anyReportable
              ? (viewer, current) {
                  final path = reportOf(current);
                  if (path == null) return;
                  unawaited(
                    KezinMenu.show(
                      viewer,
                      items: [
                        KezinMenuItem(
                          label: l10n.eventPageReportPhoto,
                          onSelected: () => unawaited(router.pushPath(path)),
                        ),
                      ],
                    ),
                  );
                }
              : null,
        ),
      ),
    );
  }
}
