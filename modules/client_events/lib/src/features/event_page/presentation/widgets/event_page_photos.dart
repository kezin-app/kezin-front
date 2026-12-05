import 'dart:async';

import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_image.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/helpers/event_media.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The photos of the event, the first being the cover, in a carousel; a
/// tap opens a photo full screen. Photos that cannot be resolved are left
/// out; no photos show nothing. The viewer offers "Report photo" through
/// `ReportRouteContract(kind: photo)` (BRQ-11 S5, R13), never to the
/// event's own organizer (A6).
class EventPagePhotos extends StatelessWidget {
  const EventPagePhotos({required this.photos, required this.title, super.key});

  final List<EventImage> photos;

  /// Names the full screen viewer.
  final String title;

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
    final isOrganizer = context.select<ParticipationBloc, bool>(
      (bloc) => bloc.state.mine?.relation == ParticipationRelation.organizer,
    );
    final registry = RepositoryProvider.of<ClientRouteRegistry>(context);
    final l10n = context.l10n;
    ReportRouteContract? reportOf(int index) {
      final mediaId = mediaIds[index];
      if (isOrganizer || mediaId == null) return null;
      final contract = ReportRouteContract(
        kind: ReportTargetKind.photo,
        targetId: mediaId,
        subject: title,
      );
      return registry.canOpen(contract) ? contract : null;
    }

    final reportable = mediaIds.indexed.any((e) => reportOf(e.$1) != null);
    return KezinGallery(
      images: images,
      layout: KezinGalleryLayout.carousel,
      onImageTap: (index) => unawaited(
        KezinImageViewer.show(
          context,
          title: title,
          images: images,
          initialIndex: index,
          moreLabel: reportable ? l10n.eventPageMenu : null,
          onMore: reportable
              ? (viewer, current) {
                  final contract = reportOf(current);
                  if (contract == null) return;
                  unawaited(
                    KezinMenu.show(
                      viewer,
                      items: [
                        KezinMenuItem(
                          label: l10n.eventPageReportPhoto,
                          onSelected: () => registry.open(contract),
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
