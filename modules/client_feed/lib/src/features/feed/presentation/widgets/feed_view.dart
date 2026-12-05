import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/popular_places/presentation/blocs/popular_places/popular_places_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_body.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_save_failure_listener.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The content of the Feed tab (BRQ-03 S1): owns its [FeedBloc] and opens
/// the event page of a card and the organizer's profile route through the
/// route contracts of `shared`, which the client app registers. A guest who
/// taps an organizer meets the registration wall and no profile request is
/// made (BRQ-03 AC10).
class FeedView extends StatelessWidget {
  const FeedView({super.key});

  @override
  Widget build(BuildContext context) {
    // Read here: a provider's create callback must not listen to the locale.
    final languageCode = Localizations.localeOf(context).languageCode;
    // Until the create-event route is registered its entries stay hidden
    // (Story 103.7); a guest meets the auth wall inside the opener.
    final canCreate = context.read<ClientRouteRegistry>().canOpen(
      const CreateEventRouteContract(),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              context.di<FeedBloc>()..add(const FeedEvent.started()),
        ),
        BlocProvider(create: (context) => context.di<FeedSaveBloc>()),
        BlocProvider(
          create: (context) =>
              context.di<FeedModeBloc>()..add(const FeedModeEvent.started()),
        ),
        BlocProvider(
          create: (context) =>
              context.di<FeedFiltersBloc>()
                ..add(const FeedFiltersEvent.started()),
        ),
        BlocProvider(
          create: (context) => context.di<FilterOptionsBloc>()
            ..add(
              FilterOptionsEvent.started(
                languageCode: languageCode,
              ),
            ),
        ),
      ],
      child: FeedSaveFailureListener(
        child: FeedBody(
          createFilterPanel: () => context.di<FilterPanelBloc>(),
          createSearch: () => context.di<SearchBloc>(),
          createPlaces: () => context.di<PopularPlacesBloc>(),
          onCreateEvent: canCreate
              ? () => context.openClientRoute(const CreateEventRouteContract())
              : null,
          onCreateEventHere: canCreate
              ? (placeId) => context.openClientRoute(
                  CreateEventRouteContract(placeId: placeId),
                )
              : null,
          onOpenEvent: (eventId) =>
              context.openClientRoute(EventRouteContract(eventId)),
          onOpenOrganizer: (userId) =>
              context.openClientRoute(ProfileRouteContract(userId)),
        ),
      ),
    );
  }
}
