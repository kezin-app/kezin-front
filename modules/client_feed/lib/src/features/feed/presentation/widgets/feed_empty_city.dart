import 'package:client_feed/src/common/popular_places/presentation/blocs/popular_places/popular_places_bloc.dart';
import 'package:client_feed/src/common/popular_places/presentation/widgets/popular_places_section.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The feed of a city with no upcoming events (BRQ-03 A12, AC13): the
/// "Popular places" of the catalog, each with "No events yet", and a "Be the
/// first" block with "Create an event". The search and the filters stay
/// above. [onCreateEvent] and [onCreateEventHere] are null while the
/// create-event route is not registered; with no places and no way to
/// create, the plain empty state with Retry shows instead.
class FeedEmptyCity extends StatelessWidget {
  const FeedEmptyCity({
    required this.createPlaces,
    required this.onRetry,
    this.onCreateEvent,
    this.onCreateEventHere,
    super.key,
  });

  /// Builds the bloc that loads the popular places.
  final PopularPlacesBloc Function() createPlaces;
  final VoidCallback onRetry;
  final VoidCallback? onCreateEvent;
  final ValueChanged<String>? onCreateEventHere;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => createPlaces()..add(const PopularPlacesEvent.started()),
    child: BlocBuilder<PopularPlacesBloc, PopularPlacesState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final onCreateEvent = this.onCreateEvent;
        if (state.places.isEmpty && onCreateEvent == null) {
          return Center(
            child: KezinStateView(
              title: l10n.feedEmptyTitle,
              description: l10n.feedEmptyDescription,
              actionLabel: l10n.feedRetry,
              onAction: onRetry,
            ),
          );
        }
        return ListView(
          // The list runs under the floating main navigation; the inset
          // lets its end scroll above the bar.
          padding: const EdgeInsets.all(KezinSpacing.spacing16).copyWith(
            bottom:
                KezinSpacing.spacing16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            if (state.places.isNotEmpty) ...[
              PopularPlacesSection(
                places: state.places,
                onCreateHere: onCreateEventHere,
              ),
              const SizedBox(height: KezinSpacing.spacing24),
            ],
            if (onCreateEvent != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KezinSpacing.spacing12,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.feedBeFirstTitle,
                      style: context.kezinText.titleMedium,
                    ),
                  ),
                  Text(
                    l10n.feedBeFirstDescription,
                    style: context.kezinText.bodyMedium?.copyWith(
                      color: context.kezinColors.onSurfaceVariant,
                    ),
                  ),
                  KezinButton(
                    label: l10n.feedCreateEvent,
                    onPressed: onCreateEvent,
                  ),
                ],
              ),
          ],
        );
      },
    ),
  );
}
