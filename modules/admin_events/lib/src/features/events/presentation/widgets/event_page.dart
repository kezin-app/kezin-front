import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/blocs/event/event_bloc.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:admin_events/src/features/events/presentation/widgets/attendance_tab.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_content_section.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_header.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_history_section.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_overview_section.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_review_section.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_status_section.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// An opened event as a page (BRQ-13 S1 step 3, S3, A1): the head, the
/// facts, the review routing, why it was returned, hidden or cancelled, the
/// description and photos as written, and the state history. Every role
/// reads it. While a refresh runs the page stays and a progress line shows
/// above it.
class EventPage extends StatefulWidget {
  const EventPage({
    required this.event,
    required this.loadedAt,
    required this.refreshing,
    this.caseId,
    super.key,
  });

  final StaffEvent event;
  final DateTime loadedAt;
  final bool refreshing;

  /// The dispute case the card is opened from, when there is one.
  final String? caseId;

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  static const _details = 0;
  static const _attendance = 1;

  int _tab = _details;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatter = EventFormatter(l10n);
    final event = widget.event;
    final refreshing = widget.refreshing;
    // A cancelled event has no Attendance tab (BRQ-13 A20).
    final showAttendance = event.hasAttendanceTab && _tab == _attendance;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(KezinSpacing.spacing24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing24,
            children: [
              if (refreshing) KezinProgress(semanticLabel: l10n.eventLoading),
              EventHeader(
                event: event,
                actions: [
                  KezinButton(
                    label: l10n.eventRefresh,
                    type: KezinButtonType.text,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: refreshing
                        ? null
                        : () => context.read<EventBloc>().add(
                            const EventRefreshedEvent(),
                          ),
                  ),
                  KezinButton(
                    label: l10n.eventBack,
                    type: KezinButtonType.outlined,
                    size: KezinButtonSize.small,
                    expand: false,
                    onPressed: () => context.router.maybePop(),
                  ),
                ],
              ),
              if (event.hasAttendanceTab)
                KezinTabs(
                  semanticLabel: l10n.eventTabsLabel,
                  selectedIndex: showAttendance ? _attendance : _details,
                  onChanged: (index) => setState(() => _tab = index),
                  tabs: [
                    KezinTab(label: l10n.eventTabDetails),
                    KezinTab(label: l10n.eventTabAttendance),
                  ],
                ),
              if (showAttendance)
                AttendanceTab(eventId: event.eventId, caseId: widget.caseId)
              else ...[
                EventOverviewSection(event: event, formatter: formatter),
                EventReviewSection(event: event, formatter: formatter),
                if (EventStatusSection.hasContent(event))
                  EventStatusSection(event: event, formatter: formatter),
                EventContentSection(event: event),
                EventHistorySection(event: event, formatter: formatter),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
