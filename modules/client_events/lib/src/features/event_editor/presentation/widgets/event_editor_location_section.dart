import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/extensions/event_editor_issue_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/place_format.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Event Location and the optional Meeting Point, two separate fields
/// (BRQ-04 R6, S7). A catalog place that is closed at the event time shows
/// "The place is closed at this time" with its hours; saving stays allowed
/// (A19, AC17). A `PlaceHoursBloc` must be provided above.
class EventEditorLocationSection extends StatefulWidget {
  const EventEditorLocationSection({
    required this.draft,
    required this.issues,
    required this.onChanged,
    required this.onPickLocation,
    required this.onPickMeetingPoint,
    super.key,
  });

  final EventDraft draft;
  final EventEditorIssueTexts issues;
  final ValueChanged<EventDraft> onChanged;
  final VoidCallback onPickLocation;
  final VoidCallback onPickMeetingPoint;

  @override
  State<EventEditorLocationSection> createState() =>
      _EventEditorLocationSectionState();
}

class _EventEditorLocationSectionState
    extends State<EventEditorLocationSection> {
  late final TextEditingController _note = TextEditingController(
    text: widget.draft.meetingPoint?.note ?? '',
  );

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void didUpdateWidget(EventEditorLocationSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.draft;
    final now = widget.draft;
    if (before.location?.placeId != now.location?.placeId ||
        before.startAt != now.startAt ||
        before.endAt != now.endAt) {
      _check();
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _check() => context.read<PlaceHoursBloc>().add(
    PlaceHoursEvent.checked(
      placeId: widget.draft.location?.placeId,
      startAt: widget.draft.startAt,
      endAt: widget.draft.endAt,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final draft = widget.draft;
    final location = draft.location;
    final meeting = draft.meetingPoint;
    final locationError = widget.issues[EventDraftField.location];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing12,
      children: [
        Text(l10n.eventEditorLocationLabel, style: text.labelLarge),
        if (location != null) ...[
          Text(
            location.placeName ?? location.address,
            style: context.kezinTextEmphasized.titleSmall,
          ),
          if (location.placeName != null)
            Text(location.address, style: text.bodyMedium),
          if (!location.hasPoint)
            Text(l10n.eventEditorLocationNoPoint, style: text.bodySmall),
        ],
        if (locationError != null)
          Text(
            locationError,
            style: text.bodySmall?.copyWith(color: context.kezinColors.error),
          ),
        KezinButton(
          label: location == null
              ? l10n.eventEditorLocationChoose
              : l10n.eventEditorLocationChange,
          type: KezinButtonType.secondary,
          onPressed: widget.onPickLocation,
        ),
        BlocBuilder<PlaceHoursBloc, PlaceHoursState>(
          builder: (context, state) {
            final closed = state.closedPlace;
            if (closed == null) return const SizedBox.shrink();
            return KezinBanner(
              title: l10n.eventPlaceClosedAtTime,
              message: placeHoursText(context, closed),
              tone: KezinBannerTone.warning,
            );
          },
        ),
        Text(l10n.eventEditorMeetingPointLabel, style: text.labelLarge),
        if (meeting != null) ...[
          Text(meeting.address, style: text.bodyMedium),
          KezinTextField(
            label: l10n.eventEditorMeetingNoteLabel,
            controller: _note,
            errorText: widget.issues[EventDraftField.meetingPoint],
            onChanged: (value) => widget.onChanged(
              draft.copyWith(meetingPoint: meeting.copyWith(note: value)),
            ),
          ),
          Row(
            spacing: KezinSpacing.spacing12,
            children: [
              Expanded(
                child: KezinButton(
                  label: l10n.eventEditorLocationChange,
                  type: KezinButtonType.secondary,
                  onPressed: widget.onPickMeetingPoint,
                ),
              ),
              Expanded(
                child: KezinButton(
                  label: l10n.eventEditorMeetingPointRemove,
                  type: KezinButtonType.text,
                  onPressed: () {
                    _note.clear();
                    widget.onChanged(draft.copyWith(meetingPoint: null));
                  },
                ),
              ),
            ],
          ),
        ] else
          KezinButton(
            label: l10n.eventEditorMeetingPointAdd,
            type: KezinButtonType.secondary,
            onPressed: widget.onPickMeetingPoint,
          ),
      ],
    );
  }
}
