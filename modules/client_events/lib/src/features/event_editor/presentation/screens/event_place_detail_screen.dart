import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_detail/place_detail_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_detail_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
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
    return BlocBuilder<PlaceDetailBloc, PlaceDetailState>(
      builder: (context, state) {
        final place = state.place;
        return Scaffold(
          appBar: KezinAppBar(
            title: l10n.eventPlaceDetailTitle,
            onBack: () => unawaited(context.router.maybePop()),
          ),
          body: SafeArea(
            child: switch (state.status) {
              SuccessStateStatus() when place != null => PlaceDetailView(
                place: place,
                onChoose: () => unawaited(
                  context.router.maybePop(locationOf(place.summary)),
                ),
              ),
              ErrorStateStatus() => KezinAnswerPage(
                status: KezinAnswerPageStatus.error,
                title: l10n.eventPlaceErrorTitle,
                description: l10n.eventPlaceErrorDescription,
                primaryActionLabel: l10n.eventPlaceRetry,
                primaryActionLoading: state.retrying,
                onPrimaryAction: () => context.read<PlaceDetailBloc>().add(
                  const PlaceDetailEvent.started(),
                ),
              ),
              _ => const KezinSkeleton(type: KezinSkeletonType.card),
            },
          ),
        );
      },
    );
  }
}
