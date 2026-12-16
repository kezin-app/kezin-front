import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The description and the photos of the event as the Organizer wrote them:
/// never translated (BRQ-13 S3). The photos open in the image viewer.
class EventContentSection extends StatelessWidget {
  const EventContentSection({required this.event, super.key});

  final StaffEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final photos = [
      for (final photo in event.photos)
        if (resolveMediaImage(photo.url) case final provider?)
          KezinGalleryImage(image: provider, alt: photo.altText),
    ];
    return KezinCaseSection(
      title: l10n.eventSectionContent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing12,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: KezinSize.pageContainerReading,
              ),
              child: Text(
                event.description,
                style: context.kezinText.bodyMedium?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
          if (photos.isNotEmpty)
            KezinGallery(
              images: photos,
              onImageTap: (index) => KezinImageViewer.show(
                context,
                errorIllustration: StatusIllustration.serverError,
                images: photos,
                title: l10n.eventSectionContent,
                initialIndex: index,
              ),
            ),
        ],
      ),
    );
  }
}
