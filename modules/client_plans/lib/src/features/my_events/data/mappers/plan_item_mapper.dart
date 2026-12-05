import 'package:client_plans/src/common/plans/data/api/kezin_plans_api.dart'
    as api;
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';

extension PlanItemMapper on api.PlanItem {
  PlanItem toEntity() => PlanItem(
    eventId: event.eventId,
    title: event.title,
    state: event.state.value,
    startAt: event.startAt,
    endAt: event.endAt,
    coverUrl: cover?.url,
    coverAlt: cover?.altText,
    placeName: placeName,
    role: role.value == 'organizer' ? PlanRole.organizer : PlanRole.participant,
    status: switch (participationStatus?.value) {
      'going' => PlanStatus.going,
      'waitlisted' => PlanStatus.waitlisted,
      'pending' => PlanStatus.pending,
      'attended' => PlanStatus.attended,
      'missed' => PlanStatus.missed,
      'unrecorded' => PlanStatus.unrecorded,
      _ => null,
    },
    waitlistPosition: waitlistPosition,
    checkOff: switch (organizerCheckOff?.value) {
      'check_off_open' => PlanCheckOff.open,
      'recorded' => PlanCheckOff.recorded,
      'not_recorded' => PlanCheckOff.notRecorded,
      _ => null,
    },
    nextAction: switch (nextAction.value) {
      'confirm_attendance' => PlanNextAction.confirmAttendance,
      'show_qr' => PlanNextAction.showQr,
      'scan_qr' => PlanNextAction.scanQr,
      'check_off' => PlanNextAction.checkOff,
      _ => PlanNextAction.none,
    },
    cancellationReason: cancellationReason,
    chat: switch (chat) {
      final entry? => PlanChat(
        readOnly: entry.readOnly,
        unreadCount: entry.readOnly ? null : entry.unreadCount,
      ),
      null => null,
    },
  );
}
