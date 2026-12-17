import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/router/client_events_router.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_tile.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_sheet_frame.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_when_sheet.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «Где» (Figma `Editor/Sheet/Where`, BRQ-04 S7, R6): the Event Location,
/// a catalog place or an address, and the optional Meeting Point as a text.
/// «Выбрать из популярных мест» and «Изменить место» open the place picker,
/// «Ввести адрес» the address entry, which works without the catalog (A21).
class EventEditorWhereSheet extends StatefulWidget {
  const EventEditorWhereSheet({super.key});

  @override
  State<EventEditorWhereSheet> createState() => _EventEditorWhereSheetState();
}

class _EventEditorWhereSheetState extends State<EventEditorWhereSheet> {
  late final TextEditingController _meeting = TextEditingController(
    text: _meetingText(context.read<EventEditorBloc>().state.draft),
  );

  /// The Meeting Point of an event made before it was one text: its address
  /// and its note.
  static String _meetingText(EventDraft draft) {
    final meeting = draft.meetingPoint;
    if (meeting == null) return '';
    final note = meeting.note.trim();
    return note.isEmpty ? meeting.address : '${meeting.address}. $note';
  }

  @override
  void dispose() {
    _meeting.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool address}) async {
    final bloc = context.read<EventEditorBloc>();
    final draft = bloc.state.draft;
    final picked = await context.router.push<DraftLocation>(
      address
          ? const EventAddressSearchRoute()
          : EventPlacePickerRoute(
              categoryId: draft.categoryId,
              startAt: draft.startAt,
              endAt: draft.endAt,
            ),
    );
    if (picked == null) return;
    bloc.add(
      EventEditorEvent.changed(bloc.state.draft.copyWith(location: picked)),
    );
  }

  void _onMeetingChanged(String value) {
    final bloc = context.read<EventEditorBloc>();
    final draft = bloc.state.draft;
    bloc.add(
      EventEditorEvent.changed(
        draft.copyWith(
          // The text is the whole Meeting Point; it sits at the place.
          meetingPoint: value.trim().isEmpty
              ? null
              : DraftMeetingPoint(address: value),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<EventEditorBloc>().state;
    final location = state.draft.location;
    final place = context.select<PlaceHoursBloc, PlaceSummary?>(
      (bloc) => bloc.state.place,
    );
    final locationError = editorIssueText(
      context,
      state,
      EventDraftField.location,
    );
    return EventEditorSheetFrame(
      block: EventEditorBlock.where,
      title: l10n.eventEditorSectionWhere,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing24,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DsSpacing.spacing12,
            children: [
              EventEditorSheetLabel(l10n.eventPagePlaceTitle),
              if (location == null) ...[
                EventEditorSheetNote(l10n.eventEditorWhereHint),
                DsButton(
                  label: l10n.eventEditorWherePopular,
                  type: DsButtonType.outlined,
                  onPressed: () => unawaited(_pick(address: false)),
                ),
                DsButton(
                  label: l10n.eventEditorWhereAddress,
                  type: DsButtonType.text,
                  onPressed: () => unawaited(_pick(address: true)),
                ),
              ] else ...[
                const EventEditorPlaceClosedBanner(),
                EventEditorChosenPlace(location: location, place: place),
                DsButton(
                  label: l10n.eventEditorWhereChange,
                  type: DsButtonType.text,
                  onPressed: () => unawaited(_pick(address: false)),
                ),
              ],
              if (locationError != null)
                EventEditorSheetNote(locationError, error: true),
            ],
          ),
          DsTextField(
            label: l10n.eventEditorMeetingPointLabel,
            controller: _meeting,
            placeholder: l10n.eventEditorMeetingPointPlaceholder,
            helperText: l10n.eventEditorMeetingPointHelper,
            errorText: editorIssueText(
              context,
              state,
              EventDraftField.meetingPoint,
            ),
            textCapitalization: TextCapitalization.sentences,
            onChanged: _onMeetingChanged,
          ),
        ],
      ),
    );
  }
}

/// The chosen Event Location: the catalog place card, selected, once the
/// catalog answered for it; the name and the address otherwise.
class EventEditorChosenPlace extends StatelessWidget {
  const EventEditorChosenPlace({
    required this.location,
    required this.place,
    super.key,
  });

  final DraftLocation location;
  final PlaceSummary? place;

  @override
  Widget build(BuildContext context) {
    final place = this.place;
    if (place != null && place.id == location.placeId) {
      return PlaceTile(place: place, selected: true);
    }
    final scheme = context.dsColors;
    final text = context.dsText;
    final name = location.placeName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: DsSpacing.spacing4,
      children: [
        if (name != null)
          Text(
            name,
            style: text.titleSmall?.copyWith(color: scheme.onSurface),
          ),
        Text(
          location.address,
          style: text.bodyMedium?.copyWith(color: scheme.onSurface),
        ),
        if (!location.hasPoint && location.placeId == null)
          Text(
            context.l10n.eventEditorLocationNoPoint,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }
}
