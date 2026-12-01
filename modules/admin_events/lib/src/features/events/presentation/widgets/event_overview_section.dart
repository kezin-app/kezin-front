import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/event_summary.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The facts of the event card (BRQ-13 S3, A1): id, kind, category,
/// languages, place, time, capacity, join policy, Organizer, counts and
/// recording status. User content is shown as written, never translated;
/// the address of a Private Event is shown to staff.
class EventOverviewSection extends StatelessWidget {
  const EventOverviewSection({
    required this.event,
    required this.formatter,
    super.key,
  });

  final StaffEvent event;
  final EventFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final restriction = event.restriction;
    final contract = AdminUserProfileRouteContract(userId: event.organizerId);
    final district = event.districtName;
    return KezinCaseSection(
      title: l10n.eventSectionOverview,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          KezinCaseFacts(
            facts: [
              KezinCaseFact(label: l10n.eventFactId, value: event.eventId),
              KezinCaseFact(
                label: l10n.eventFactOrganizer,
                value: event.organizerDeleted
                    ? l10n.eventsDeletedUser
                    : event.organizerName,
              ),
              KezinCaseFact(
                label: l10n.eventFactCategory,
                value: event.categoryName,
              ),
              KezinCaseFact(
                label: l10n.eventFactLanguages,
                value: event.languages.isEmpty
                    ? l10n.eventsEmptyValue
                    : event.languages
                          .map((item) => item.label(l10n))
                          .join(', '),
              ),
              KezinCaseFact(
                label: l10n.eventFactWhen,
                value: formatter.range(event.startAt, event.endAt),
              ),
              KezinCaseFact(
                label: l10n.eventFactCity,
                value: district == null
                    ? event.cityName
                    : '${event.cityName}, $district',
              ),
              KezinCaseFact(
                label: event.kind == EventKind.private
                    ? l10n.eventFactPrivateAddress
                    : l10n.eventFactAddress,
                value: event.address,
              ),
              KezinCaseFact(
                label: l10n.eventFactMeetingPoint,
                value:
                    [
                      ?event.meetingPointAddress,
                      ?event.meetingPointNote,
                    ].join(' - ').isEmpty
                    ? l10n.eventsEmptyValue
                    : [
                        ?event.meetingPointAddress,
                        ?event.meetingPointNote,
                      ].join(' - '),
              ),
              KezinCaseFact(
                label: l10n.eventFactCapacity,
                value: formatter.count(event.capacity),
              ),
              KezinCaseFact(
                label: l10n.eventFactJoinPolicy,
                value: event.joinPolicy.label(l10n),
              ),
              KezinCaseFact(
                label: l10n.eventFactCounts,
                value: l10n.eventCountsValue(
                  event.counts.going,
                  event.counts.confirmed,
                  event.counts.waitlist,
                  event.counts.pending,
                ),
              ),
              KezinCaseFact(
                label: l10n.eventFactRecording,
                value: event.recordingStatus.label(l10n),
              ),
              KezinCaseFact(
                label: l10n.eventFactCreated,
                value: formatter.dateTime(event.createdAt),
              ),
              KezinCaseFact(
                label: l10n.eventFactFirstPublished,
                value: formatter.dateTimeOrDash(event.firstPublishedAt),
              ),
              if (restriction != null)
                KezinCaseFact(
                  label: l10n.eventFactRestriction,
                  value: l10n.eventRestrictionValue(
                    restriction.ageMin?.toString() ?? l10n.eventsEmptyValue,
                    restriction.ageMax?.toString() ?? l10n.eventsEmptyValue,
                    restriction.gender?.label(l10n) ?? l10n.eventsEmptyValue,
                    restriction.justification,
                  ),
                ),
            ],
          ),
          if (context.canOpenAdminRoute(contract))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KezinButton(
                label: l10n.eventOpenOrganizer,
                type: KezinButtonType.outlined,
                size: KezinButtonSize.small,
                expand: false,
                onPressed: () => context.openAdminRoute(contract),
              ),
            ),
        ],
      ),
    );
  }
}
