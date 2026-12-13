import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/blocs/attendance/attendance_bloc.dart';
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
/// reads it. While a refresh runs the page stays and the Refresh button shows
/// its loading state.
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
    return BlocListener<AttendanceBloc, AttendanceState>(
      // A correction changes the recording status the card shows: read the
      // card again (BRQ-13 S7 step 4).
      listenWhen: (previous, current) =>
          current.attendance != null &&
          previous.attendance?.recordingStatus !=
              current.attendance?.recordingStatus,
      listener: (context, state) {
        if (state.attendance?.recordingStatus != widget.event.recordingStatus) {
          context.read<EventBloc>().add(const EventRefreshedEvent());
        }
      },
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing24,
          children: [
            EventHeader(
              event: event,
              refreshing: refreshing,
              onRefresh: () => context.read<EventBloc>().add(
                const EventRefreshedEvent(),
              ),
              onBack: () => context.router.maybePop(),
            ),
            if (event.hasAttendanceTab)
              KezinTabs(
                layout: KezinTabsLayout.scrollable,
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
              // Why the event is not shown comes before the facts.
              if (EventStatusSection.hasContent(event))
                EventStatusSection(
                  event: event,
                  formatter: formatter,
                  divider: false,
                ),
              EventOverviewSection(
                event: event,
                formatter: formatter,
                divider: EventStatusSection.hasContent(event),
              ),
              EventReviewSection(event: event, formatter: formatter),
              EventContentSection(event: event),
              EventHistorySection(event: event, formatter: formatter),
            ],
          ],
        ),
      ),
    );
  }
}
