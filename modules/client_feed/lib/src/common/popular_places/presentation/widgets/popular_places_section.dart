import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// "Popular places" of a city without upcoming events (BRQ-03 A12, AC13):
/// a card per place with "No events yet" instead of a count. With
/// [onCreateHere] each card has "Create an event here", which starts the
/// event at that place; null hides it (the create-event route is not
/// registered).
class PopularPlacesSection extends StatelessWidget {
  const PopularPlacesSection({
    required this.places,
    this.onCreateHere,
    super.key,
  });

  final List<PopularPlace> places;
  final ValueChanged<String>? onCreateHere;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onCreateHere = this.onCreateHere;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.popularPlacesTitle,
            style: context.kezinText.titleMedium,
          ),
        ),
        for (final place in places)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing8,
            children: [
              KezinLocationCard(
                title: place.name,
                activityLabel: l10n.popularPlacesNoEvents,
                kindLabel: place.kindLabel,
                address: place.address,
                description: place.description,
                cover: _cover(context, place),
                coverAlt: place.coverAlt,
              ),
              if (onCreateHere != null)
                KezinButton(
                  label: l10n.popularPlacesCreateHere,
                  type: KezinButtonType.outlined,
                  size: KezinButtonSize.small,
                  expand: false,
                  semanticLabel: l10n.popularPlacesCreateHereFor(place.name),
                  onPressed: () => onCreateHere(place.id),
                ),
            ],
          ),
      ],
    );
  }

  ImageProvider? _cover(BuildContext context, PopularPlace place) {
    final url = place.coverUrl;
    if (url == null) return null;
    return resolveMediaImage(
      url,
      baseUrl: Env.api.url,
      version: url,
      maxWidth: mediaDecodeSize(context, 320),
    );
  }
}
