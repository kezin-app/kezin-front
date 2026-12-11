import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/location/presentation/blocs/district_picker/district_picker_bloc.dart';
import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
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
/// the event page of a card, the page of a place, the organizer's profile
/// and the event form by path (`ClientEventsPaths`, `ClientProfilePaths`). A
/// guest who taps an organizer meets the registration wall (the app router
/// guard) and no profile request is made (BRQ-03 AC10).
class FeedView extends StatelessWidget {
  const FeedView({super.key});

  @override
  Widget build(BuildContext context) {
    // Read here: a provider's create callback must not listen to the locale.
    final languageCode = Localizations.localeOf(context).languageCode;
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
          create: (context) =>
              context.di<PopularPlacesBloc>()
                ..add(const PopularPlacesEvent.started()),
        ),
        BlocProvider(
          create: (context) =>
              context.di<NearYouBloc>()..add(const NearYouEvent.started()),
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
          createDistrictPicker: () => context.di<DistrictPickerBloc>(),
          // A guest meets sign-in inside the app router guard (Story 103.7).
          onCreateEvent: () => unawaited(
            context.router.pushPath(ClientEventsPaths.createEvent()),
          ),
          onOpenPlace: (placeId) => unawaited(
            context.router.pushPath(
              ClientEventsPaths.placePageOf(placeId),
            ),
          ),
          onOpenAllPlaces: () => unawaited(
            context.router.pushPath(ClientEventsPaths.popularPlaces),
          ),
          onOpenEvent: (eventId) => unawaited(
            context.router.pushPath(ClientEventsPaths.eventPageOf(eventId)),
          ),
          onOpenOrganizer: (userId) => unawaited(
            context.router.pushPath(ClientProfilePaths.publicProfileOf(userId)),
          ),
        ),
      ),
    );
  }
}
