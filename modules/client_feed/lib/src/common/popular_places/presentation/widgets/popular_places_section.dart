import 'package:client_feed/src/common/popular_places/domain/entities/popular_place.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// "Popular places" of the feed (BRQ-03 S1 step 6, A12): a section header and
/// a horizontal carousel of place tiles with the kind, the name and the
/// number of upcoming events ("No events yet" at none). A tap on a card opens
/// the page of the place ([onOpenPlace]), which holds "Create an event here"
/// (AC13); null leaves the cards static. "All" opens the whole catalog
/// ([onOpenAll]); null hides it.
class PopularPlacesSection extends StatelessWidget {
  const PopularPlacesSection({
    required this.places,
    this.onOpenPlace,
    this.onOpenAll,
    super.key,
  });

  final List<PopularPlace> places;
  final ValueChanged<String>? onOpenPlace;
  final VoidCallback? onOpenAll;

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
            actionLabel: onOpenAll == null ? null : l10n.feedAll,
            onAction: onOpenAll,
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
                  child: _PlaceTile(place: place, onOpenPlace: onOpenPlace),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({required this.place, required this.onOpenPlace});

  final PopularPlace place;
  final ValueChanged<String>? onOpenPlace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onOpenPlace = this.onOpenPlace;
    final count = place.upcomingEventsCount ?? 0;
    return KezinLocationCard(
      title: place.name,
      activityLabel: count > 0
          ? l10n.popularPlacesEventsCount(count)
          : l10n.popularPlacesNoEvents,
      kindLabel: place.kindLabel,
      cover: _cover(context),
      coverAlt: place.coverAlt,
      onTap: onOpenPlace == null ? null : () => onOpenPlace(place.id),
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
