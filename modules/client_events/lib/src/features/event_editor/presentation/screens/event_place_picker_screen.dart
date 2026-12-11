import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/router/client_events_router.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_list_view.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Event Location picker (Figma «Популярные места», BRQ-04 S7): the
/// catalog of popular places, with «Ввести адрес» always at the bottom
/// (S7.5, A21). Closes with the chosen [DraftLocation]; closing without a
/// choice returns null.
@RoutePage()
class EventPlacePickerScreen extends StatelessWidget {
  const EventPlacePickerScreen({
    this.categoryId,
    this.startAt,
    this.endAt,
    super.key,
  });

  /// The event's category, selected in the filter from the start.
  final String? categoryId;

  /// The event time the places' hours are judged against (A19).
  final DateTime? startAt;
  final DateTime? endAt;

  /// Opens a step of the picker and closes with what was chosen there.
  Future<void> _pick(
    BuildContext context,
    PageRouteInfo<Object?> step,
  ) async {
    final picked = await context.router.push<DraftLocation>(step);
    if (picked != null && context.mounted) {
      unawaited(context.router.maybePop(picked));
    }
  }

  void _open(BuildContext context, PlaceSummary place) => unawaited(
    _pick(
      context,
      EventPlaceDetailRoute(
        placeId: place.id,
        startAt: startAt,
        endAt: endAt,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (context) =>
          context.di<PlaceListBloc>(
              param1: ListEventPlacesParams(
                categoryId: categoryId,
                startAt: startAt,
                endAt: endAt,
              ),
            )
            ..add(const PlaceListEvent.started())
            ..add(
              PlaceListEvent.categoriesRequested(languageCode),
            ),
      child: Scaffold(
        appBar: KezinModalAppBar(
          title: l10n.eventPlaceTitle,
          cancelLabel: l10n.eventEditorCancel,
          onCancel: () => unawaited(context.router.maybePop()),
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: PlaceListView(onOpen: (place) => _open(context, place)),
        ),
        bottomNavigationBar: KezinBottomActionBar(
          primary: KezinBottomAction(
            label: l10n.eventPlaceEnterAddress,
            onPressed: () => unawaited(
              _pick(context, const EventAddressSearchRoute()),
            ),
          ),
        ),
      ),
    );
  }
}
