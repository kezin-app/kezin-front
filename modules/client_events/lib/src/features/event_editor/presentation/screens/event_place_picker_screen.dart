import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/router/client_events_router.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/address_search/address_search_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/address_search_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_list_view.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Event Location picker (BRQ-04 S7): popular places, or an address with
/// a map point. With [addressOnly] (the Meeting Point, R6) only the address
/// search is offered. Closes with the chosen [DraftLocation]; closing
/// without a choice returns null.
@RoutePage()
class EventPlacePickerScreen extends StatefulWidget {
  const EventPlacePickerScreen({
    this.addressOnly = false,
    this.categoryId,
    this.startAt,
    this.endAt,
    super.key,
  });

  final bool addressOnly;

  /// The event's category, for "Fits my category".
  final String? categoryId;

  /// The event time the places' hours are judged against (A19).
  final DateTime? startAt;
  final DateTime? endAt;

  @override
  State<EventPlacePickerScreen> createState() => _EventPlacePickerScreenState();
}

class _EventPlacePickerScreenState extends State<EventPlacePickerScreen> {
  late final PlaceListBloc _places = context.di<PlaceListBloc>(
    param1: ListEventPlacesParams(
      categoryId: widget.categoryId,
      startAt: widget.startAt,
      endAt: widget.endAt,
    ),
  )..add(const PlaceListEvent.started());
  late final AddressSearchBloc _addresses = context.di<AddressSearchBloc>();
  late int _tab = widget.addressOnly ? 1 : 0;

  @override
  void dispose() {
    unawaited(_places.close());
    unawaited(_addresses.close());
    super.dispose();
  }

  Future<void> _open(PlaceSummary place) async {
    final picked = await context.router.push<DraftLocation>(
      EventPlaceDetailRoute(
        placeId: place.id,
        startAt: widget.startAt,
        endAt: widget.endAt,
      ),
    );
    if (picked != null && mounted) {
      unawaited(context.router.maybePop(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _places),
        BlocProvider.value(value: _addresses),
      ],
      child: Scaffold(
        appBar: KezinAppBar(
          title: l10n.eventPlaceTitle,
          onBack: () => unawaited(context.router.maybePop()),
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (!widget.addressOnly)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: KezinSegmentedControl(
                    segments: [
                      KezinSegment(label: l10n.eventPlaceTabPlaces),
                      KezinSegment(label: l10n.eventPlaceTabAddress),
                    ],
                    selectedIndex: _tab,
                    onChanged: (index) => setState(() => _tab = index),
                  ),
                ),
              Expanded(
                child: _tab == 0
                    ? PlaceListView(
                        canFilterByCategory: widget.categoryId != null,
                        onOpen: (place) => unawaited(_open(place)),
                        onEnterAddress: () => setState(() => _tab = 1),
                      )
                    : AddressSearchView(
                        onPicked: (location) =>
                            unawaited(context.router.maybePop(location)),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
