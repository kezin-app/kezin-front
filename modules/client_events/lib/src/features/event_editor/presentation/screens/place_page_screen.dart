import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_detail/place_detail_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_events/place_events_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_detail_body.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_events_section.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The page of a catalog place opened from "Popular places" (BRQ-03 A12,
/// AC13): the details of the place and "Create an event here", which opens
/// the event form with the place filled in. The upcoming events at the place
/// follow the details (BRQ-04 R24); they load once the place has loaded, and
/// their next page when a scroll ends near the bottom.
@RoutePage()
class PlacePageScreen extends StatelessWidget implements AutoRouteWrapper {
  const PlacePageScreen({@PathParam() required this.placeId, super.key});

  final String placeId;

  /// How close to the bottom a scroll asks for the next page of events.
  static const double _nextPageExtent = 600;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            context.di<PlaceDetailBloc>(param1: GetEventPlaceParams(placeId))
              ..add(const PlaceDetailEvent.started()),
      ),
      BlocProvider(
        create: (context) => context.di<PlaceEventsBloc>(param1: placeId),
      ),
    ],
    child: this,
  );

  bool _onScrollEnd(BuildContext context, ScrollEndNotification scroll) {
    if (scroll.metrics.axis == Axis.vertical &&
        scroll.metrics.extentAfter < _nextPageExtent) {
      context.read<PlaceEventsBloc>().add(const PlaceEventsEvent.requested());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<PlaceDetailBloc, PlaceDetailState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status is SuccessStateStatus,
      listener: (context, state) => context.read<PlaceEventsBloc>().add(
        const PlaceEventsEvent.requested(),
      ),
      child: NotificationListener<ScrollEndNotification>(
        onNotification: (scroll) => _onScrollEnd(context, scroll),
        child: PlaceDetailBody(
          actionLabel: l10n.eventPlaceCreateHere,
          onAction: (place) => unawaited(
            context.router.pushPath(
              ClientEventsPaths.createEvent(placeId: place.id),
            ),
          ),
          onBack: () => unawaited(context.router.maybePop()),
          errorTitle: l10n.eventPlacePageErrorTitle,
          errorDescription: l10n.eventPlacePageErrorDescription,
          footer: const PlaceEventsSection(),
        ),
      ),
    );
  }
}
