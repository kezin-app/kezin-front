import 'package:client_events/src/common/participation/data/api/kezin_participation_api.dart'
    as api;
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/reliability_restriction_notice.dart';

extension ParticipationMeResponseMapper on api.ParticipationMeResponse {
  MyParticipation toEntity() => MyParticipation(
    eventId: eventId,
    relation: ParticipationRelation.fromKey(relation),
    joinMode: ParticipationJoinMode.fromKey(joinMode),
    waitlistPosition: waitlist?.position,
    confirmation: ConfirmationStatus.fromKey(confirmation?.status ?? 'none'),
    confirmationOpensAt: confirmationWindow?.opensAt,
    confirmationClosesAt: confirmationWindow?.closesAt,
    leaveIsLateWithdrawal: leaveIsLateWithdrawal ?? false,
    restriction: reliabilityRestriction?.toEntity(),
  );
}

extension on api.ParticipationRestrictionNotice {
  ReliabilityRestrictionNotice toEntity() => ReliabilityRestrictionNotice(
    decisionId: decisionId,
    reason: reason,
    appealable: appealable,
  );
}
