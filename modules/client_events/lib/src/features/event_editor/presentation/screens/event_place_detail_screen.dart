import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_detail/place_detail_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_detail_body.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The details of a catalog place (BRQ-04 S7.3) with «Выбрать это место»
/// (S7.4): closes with the place as the [DraftLocation] of the event.
@RoutePage()
class EventPlaceDetailScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const EventPlaceDetailScreen({
    required this.placeId,
    this.startAt,
    this.endAt,
    super.key,
  });

  final String placeId;
  final DateTime? startAt;
  final DateTime? endAt;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<PlaceDetailBloc>(
      param1: GetEventPlaceParams(
        placeId,
        startAt: startAt,
        endAt: endAt,
      ),
    )..add(const PlaceDetailEvent.started()),
    child: this,
  );

  static DraftLocation locationOf(PlaceSummary place) => DraftLocation(
    address: place.addressText,
    placeId: place.id,
    placeName: place.name,
    latitude: place.latitude,
    longitude: place.longitude,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PlaceDetailBody(
      actionLabel: l10n.eventPlaceChoose,
      onAction: (place) =>
          unawaited(context.router.maybePop(locationOf(place))),
      onBack: () => unawaited(context.router.maybePop()),
      errorTitle: l10n.eventPlaceErrorTitle,
      errorDescription: l10n.eventPlaceErrorDescription,
    );
  }
}
