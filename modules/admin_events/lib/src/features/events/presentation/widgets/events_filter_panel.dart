import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_filter_chips.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The filter panel of the event lookup (BRQ-13 S3 steps 1-2, R3, A1): the
/// state, the kind, the post-review flag, an Organizer id and a start
/// range, kept as a draft that reaches the list only on Apply.
class EventsFilterPanel extends StatefulWidget {
  const EventsFilterPanel({
    required this.filter,
    required this.onApply,
    required this.onClose,
    super.key,
  });

  /// The filters now applied.
  final EventFilter filter;
  final ValueChanged<EventFilter> onApply;
  final VoidCallback onClose;

  @override
  State<EventsFilterPanel> createState() => _EventsFilterPanelState();
}

class _EventsFilterPanelState extends State<EventsFilterPanel> {
  static const _all = 'all';

  late EventFilter _draft = widget.filter;

  /// Rebuilds the period field on Reset, with any text that is not a period.
  int _resets = 0;
  late final TextEditingController _organizer = TextEditingController(
    text: widget.filter.organizerId,
  );

  @override
  void dispose() {
    _organizer.dispose();
    super.dispose();
  }

  DateTimeRange? get _range {
    final from = _draft.startFrom;
    final to = _draft.startTo;
    return from == null || to == null
        ? null
        : DateTimeRange(start: from, end: to);
  }

  void _reset() {
    _organizer.clear();
    setState(() {
      _resets++;
      _draft = _draft.copyWith(
        organizerId: '',
        clearState: true,
        clearKind: true,
        postReviewFlagged: false,
        clearRange: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    return KezinDesktopFilterPanel(
      title: l10n.eventsFilters,
      subtitle: l10n.eventsFiltersSubtitle,
      resetLabel: l10n.eventsFiltersReset,
      onReset: _draft.activeCount > 0 ? _reset : null,
      applyLabel: l10n.eventsFiltersApply,
      onApply: () => widget.onApply(
        _draft.copyWith(organizerId: _organizer.text.trim()),
      ),
      onClose: widget.onClose,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          KezinFilterGroup(
            title: l10n.eventsFilterState,
            content: EventFilterChips(
              semanticLabel: l10n.eventsFilterState,
              choices: [
                EventFilterChoice(id: _all, label: l10n.eventsFilterAll),
                for (final state in EventLifecycle.values)
                  EventFilterChoice(id: state.name, label: state.label(l10n)),
              ],
              selectedId: _draft.state?.name ?? _all,
              onSelected: (id) => setState(
                () => _draft = _draft.copyWith(
                  state: EventLifecycle.values.asNameMap()[id],
                  clearState: id == _all,
                ),
              ),
            ),
          ),
          KezinFilterGroup(
            title: l10n.eventsFilterKind,
            content: EventFilterChips(
              semanticLabel: l10n.eventsFilterKind,
              choices: [
                EventFilterChoice(id: _all, label: l10n.eventsFilterAll),
                for (final kind in EventKind.values)
                  EventFilterChoice(id: kind.name, label: kind.label(l10n)),
              ],
              selectedId: _draft.kind?.name ?? _all,
              onSelected: (id) => setState(
                () => _draft = _draft.copyWith(
                  kind: EventKind.values.asNameMap()[id],
                  clearKind: id == _all,
                ),
              ),
            ),
          ),
          KezinCheckbox(
            selection: _draft.postReviewFlagged
                ? KezinCheckboxSelection.checked
                : KezinCheckboxSelection.unchecked,
            label: l10n.eventsFilterPostReviewFlagged,
            onChanged: (value) => setState(
              () => _draft = _draft.copyWith(postReviewFlagged: value),
            ),
          ),
          KezinTextField(
            label: l10n.eventsFilterOrganizer,
            controller: _organizer,
            helperText: l10n.eventsFilterOrganizerHelper,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F-]')),
            ],
            maxLength: 36,
            onChanged: (_) => setState(() {}),
          ),
          KezinDateRangeField(
            key: ValueKey(_resets),
            label: l10n.eventsFilterStartRange,
            firstDate: DateTime(now.year - 3),
            lastDate: DateTime(now.year + 3, 12, 31),
            applyLabel: l10n.eventsFiltersApply,
            cancelLabel: l10n.eventsFilterCancel,
            value: _range,
            onChanged: (range) => setState(
              () => _draft = range == null
                  ? _draft.copyWith(clearRange: true)
                  : _draft.copyWith(
                      startFrom: DateTime(
                        range.start.year,
                        range.start.month,
                        range.start.day,
                      ),
                      startTo: DateTime(
                        range.end.year,
                        range.end.month,
                        range.end.day,
                        23,
                        59,
                        59,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
