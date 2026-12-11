import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_list_view.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Every popular place, opened by "All" of "Popular places" on the feed
/// (BRQ-03 S1 step 6): the catalog of the place picker to look through. A
/// tap opens the page of the place; there is no event to choose it for, so
/// no "Enter address".
@RoutePage()
class PopularPlacesScreen extends StatelessWidget {
  const PopularPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (context) =>
          context.di<PlaceListBloc>(param1: const ListEventPlacesParams())
            ..add(const PlaceListEvent.started())
            ..add(PlaceListEvent.categoriesRequested(languageCode)),
      child: Scaffold(
        appBar: KezinAppBar(
          title: context.l10n.eventPlacePopularTitle,
          onBack: () => unawaited(context.router.maybePop()),
        ),
        body: SafeArea(
          top: false,
          // The list scrolls under the home indicator and keeps it clear.
          bottom: false,
          child: PlaceListView(
            canEnterAddress: false,
            onOpen: (place) => unawaited(
              context.router.pushPath(
                ClientEventsPaths.placePageOf(place.id),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
