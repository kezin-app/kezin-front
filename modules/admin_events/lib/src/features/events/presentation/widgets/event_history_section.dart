import 'package:admin_events/gen/l10n/admin_events_localizations.dart';
import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The state history and the edits of the event in the order the server
/// sent them (BRQ-13 S1 step 3, A1, R6). Entries are read-only: there is no
/// edit or delete control. A step taken in a case links to the case when
/// the moderation module can open it.
class EventHistorySection extends StatelessWidget {
  const EventHistorySection({
    required this.event,
    required this.formatter,
    super.key,
  });

  final StaffEvent event;
  final EventFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        KezinCaseSection(
          title: l10n.eventSectionHistory,
          child: KezinCaseTimeline(
            label: l10n.eventSectionHistory,
            emptyLabel: l10n.eventHistoryEmpty,
            entries: [
              for (final step in event.transitions)
                KezinCaseTimelineEntry(
                  statusLabel: step.toState.label(l10n),
                  timeLabel: formatter.dateTime(step.createdAt),
                  actorLabel: step.actorKind.label(l10n),
                  detailLabel: step.reason,
                  detailLabels: [
                    ?_fromLabel(l10n, step.fromState),
                  ],
                  trailing: step.caseId == null
                      ? null
                      : _CaseLink(caseId: step.caseId),
                ),
            ],
          ),
        ),
        KezinCaseSection(
          title: l10n.eventSectionChanges,
          child: KezinCaseTimeline(
            label: l10n.eventSectionChanges,
            emptyLabel: l10n.eventChangesEmpty,
            entries: [
              for (final change in event.changes)
                KezinCaseTimelineEntry(
                  statusLabel: l10n.eventChangeEdited,
                  timeLabel: formatter.dateTime(change.changedAt),
                  detailLabel: change.changedFields.join(', '),
                  detailLabels: [
                    if (change.withinTwoHoursOfStart)
                      l10n.eventChangeWithinTwoHours,
                    if (change.countedAsCancellation)
                      l10n.eventChangeCountedAsCancellation,
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String? _fromLabel(AdminEventsLocalizations l10n, EventLifecycle? from) =>
    from == null ? null : l10n.eventHistoryFrom(from.label(l10n));

class _CaseLink extends StatelessWidget {
  const _CaseLink({required this.caseId});

  final String? caseId;

  @override
  Widget build(BuildContext context) {
    final id = caseId;
    if (id == null) return const SizedBox.shrink();
    final contract = AdminCaseRouteContract(caseId: id);
    if (!context.canOpenAdminRoute(contract)) return const SizedBox.shrink();
    return KezinButton(
      label: context.l10n.eventOpenCase,
      type: KezinButtonType.text,
      size: KezinButtonSize.small,
      expand: false,
      onPressed: () => context.openAdminRoute(contract),
    );
  }
}
