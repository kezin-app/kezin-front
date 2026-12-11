import 'package:client_feed/src/common/popular_places/presentation/blocs/popular_places/popular_places_bloc.dart';
import 'package:client_feed/src/common/popular_places/presentation/widgets/popular_places_section.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_near_you_section.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "Popular places" (when the city has places) and "Near you" above the
/// event sections (BRQ-03 S1 step 6). Needs a [PopularPlacesBloc] and a
/// `NearYouBloc` above it. [onOpenPlace] opens the page of a place
/// (null leaves the cards static), [onOpenAllPlaces] the whole catalog
/// (null hides "All").
class FeedDiscovery extends StatelessWidget {
  const FeedDiscovery({
    this.onOpenPlace,
    this.onOpenAllPlaces,
    this.showNearYou = true,
    super.key,
  });

  final ValueChanged<String>? onOpenPlace;
  final VoidCallback? onOpenAllPlaces;

  /// False in a city without events: there is nothing near to rank.
  final bool showNearYou;

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PopularPlacesBloc>().state.places;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        if (places.isNotEmpty)
          PopularPlacesSection(
            places: places,
            onOpenPlace: onOpenPlace,
            onOpenAll: onOpenAllPlaces,
          ),
        if (showNearYou)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: KezinSpacing.spacing16),
            child: FeedNearYouSection(),
          ),
      ],
    );
  }
}
