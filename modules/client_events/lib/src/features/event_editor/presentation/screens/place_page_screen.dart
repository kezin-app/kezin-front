import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_detail/place_detail_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_detail_body.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The page of a catalog place opened from "Popular places" (BRQ-03 A12,
/// AC13): the details of the place and "Create an event here", which opens
/// the event form with the place filled in.
@RoutePage()
class PlacePageScreen extends StatelessWidget implements AutoRouteWrapper {
  const PlacePageScreen({@PathParam() required this.placeId, super.key});

  final String placeId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<PlaceDetailBloc>(param1: GetEventPlaceParams(placeId))
          ..add(const PlaceDetailEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PlaceDetailBody(
      actionLabel: l10n.eventPlaceCreateHere,
      onAction: (place) => unawaited(
        context.router.pushPath(
          ClientEventsPaths.createEvent(placeId: place.id),
        ),
      ),
      onBack: () => unawaited(context.router.maybePop()),
      errorTitle: l10n.eventPlacePageErrorTitle,
      errorDescription: l10n.eventPlacePageErrorDescription,
    );
  }
}
