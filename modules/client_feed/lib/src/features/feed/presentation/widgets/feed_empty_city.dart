import 'package:client_feed/src/common/popular_places/presentation/blocs/popular_places/popular_places_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_centered_state.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_discovery.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The feed of a city with no upcoming events (BRQ-03 A12, AC13): the
/// "Popular places" of the catalog, each with "No events yet" and opening its
/// page, and a "Be the first" block with "Create an event" in place of the
/// event sections. The header, the title, the search and the filters stay
/// above. [onCreateEvent] is null while the create-event route is not
/// registered; with no places and no way to
/// create, the plain empty state with Retry shows instead. Needs a
/// [PopularPlacesBloc] above it.
class FeedEmptyCity extends StatelessWidget {
  const FeedEmptyCity({
    required this.onRetry,
    this.onCreateEvent,
    this.onOpenPlace,
    this.onOpenAllPlaces,
    super.key,
  });

  final VoidCallback onRetry;
  final VoidCallback? onCreateEvent;
  final ValueChanged<String>? onOpenPlace;
  final VoidCallback? onOpenAllPlaces;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onCreateEvent = this.onCreateEvent;
    final places = context.watch<PopularPlacesBloc>().state.places;
    if (places.isEmpty && onCreateEvent == null) {
      return FeedCenteredState(
        child: KezinStateView(
          illustration: StatusIllustration.empty,
          title: l10n.feedEmptyTitle,
          description: l10n.feedEmptyDescription,
          actionLabel: l10n.feedRetry,
          onAction: onRetry,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        FeedDiscovery(
          onOpenPlace: onOpenPlace,
          onOpenAllPlaces: onOpenAllPlaces,
          showNearYou: false,
        ),
        if (onCreateEvent != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KezinSpacing.spacing16,
            ),
            child: _BeFirstCard(onCreateEvent: onCreateEvent),
          ),
      ],
    );
  }
}

/// "Be the first" with "Create an event", in place of the event sections.
class _BeFirstCard extends StatelessWidget {
  const _BeFirstCard({required this.onCreateEvent});

  final VoidCallback onCreateEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: KezinShape.radiusLarge,
      ),
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing12,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.feedBeFirstTitle,
                style: context.kezinText.titleLarge?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
            Text(
              l10n.feedBeFirstDescription,
              style: context.kezinText.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            KezinButton(
              label: l10n.feedCreateEvent,
              onPressed: onCreateEvent,
            ),
          ],
        ),
      ),
    );
  }
}
