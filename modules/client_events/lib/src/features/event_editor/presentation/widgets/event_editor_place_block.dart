import 'package:client_events/src/common/event_view/presentation/widgets/event_page_where.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_preview.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «Место встречи» and «Точка сбора» as the event page shows them, in the
/// editor (Figma `Editor/Place`): the catalog place card and the map with
/// the Meeting Point. Shown once a place is chosen; every heading carries
/// «Изменить», which opens the «Где» sheet.
class EventEditorPlaceBlock extends StatelessWidget {
  const EventEditorPlaceBlock({
    required this.onOpen,
    this.mapLayerBuilder,
    super.key,
  });

  final VoidCallback onOpen;

  /// Replaces the OpenStreetMap layer in tests.
  final EventMapLayerBuilder? mapLayerBuilder;

  @override
  Widget build(BuildContext context) {
    final draft = context.select<EventEditorBloc, EventDraft>(
      (bloc) => bloc.state.draft,
    );
    if (draft.location == null) return const SizedBox.shrink();
    final place = context.select<PlaceHoursBloc, PlaceSummary?>(
      (bloc) => bloc.state.place,
    );
    return EventPageWhere(
      location: previewLocation(draft),
      meetingPoint: previewMeetingPoint(draft),
      place: previewPlace(draft, place),
      mapLayerBuilder: mapLayerBuilder,
      actionLabel: context.l10n.eventEditorChange,
      onAction: onOpen,
    );
  }
}
