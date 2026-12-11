import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// "Popular places" of the feed (BRQ-03 S1 step 6, A12): a section header and
/// a horizontal carousel of place tiles with the kind, the name and the
/// number of upcoming events ("No events yet" at none). The cards are not
/// tappable (there is no place page yet). With [onCreateHere] each card has
/// "Create an event here" under it, which starts the event at that place
/// (the empty city, AC13); null hides it.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing16,
          ),
          child: KezinSectionHeader(
            title: l10n.popularPlacesTitle,
            description: l10n.popularPlacesSubtitle,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing16,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing12,
            children: [
              for (final place in places)
                SizedBox(
                  width: KezinSize.locationCardTileWidth,
                  child: _PlaceTile(place: place, onCreateHere: onCreateHere),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({required this.place, required this.onCreateHere});

  final PopularPlace place;
  final ValueChanged<String>? onCreateHere;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onCreateHere = this.onCreateHere;
    final count = place.upcomingEventsCount ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        KezinLocationCard(
          title: place.name,
          activityLabel: count > 0
              ? l10n.popularPlacesEventsCount(count)
              : l10n.popularPlacesNoEvents,
          kindLabel: place.kindLabel,
          cover: _cover(context),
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
    );
  }

  ImageProvider? _cover(BuildContext context) {
    final url = place.coverUrl;
    if (url == null) return null;
    return resolveMediaImage(
      url,
      baseUrl: Env.api.url,
      version: url,
      maxWidth: mediaDecodeSize(context, KezinSize.locationCardTileWidth),
    );
  }
}
