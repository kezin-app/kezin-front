import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/reliability_restriction_notice.dart';
import 'package:equatable/equatable.dart';

/// The signed-in viewer's own relation to one event (`participations_get_my_
/// participation`, BRQ-05 4.6): only their own data, nothing about others.
class MyParticipation extends Equatable {
  const MyParticipation({
    required this.eventId,
    required this.relation,
    required this.joinMode,
    this.waitlistPosition,
    this.confirmation = ConfirmationStatus.none,
    this.confirmationOpensAt,
    this.confirmationClosesAt,
    this.leaveIsLateWithdrawal = false,
    this.restriction,
  });

  final String eventId;
  final ParticipationRelation relation;
  final ParticipationJoinMode joinMode;
  final int? waitlistPosition;
  final ConfirmationStatus confirmation;

  /// The window [start - 24 h, start) in which "I'm coming" is possible
  /// (BRQ-05 R7).
  final DateTime? confirmationOpensAt;
  final DateTime? confirmationClosesAt;

  /// Leaving now would be recorded privately as a late withdrawal (R9).
  final bool leaveIsLateWithdrawal;
  final ReliabilityRestrictionNotice? restriction;

  /// Whether "I'm coming" can be tapped at [now] (a going participant, inside
  /// the window, not confirmed yet or asked to confirm again).
  bool canConfirmAt(DateTime now) {
    final opens = confirmationOpensAt;
    final closes = confirmationClosesAt;
    if (relation != ParticipationRelation.going ||
        opens == null ||
        closes == null) {
      return false;
    }
    return !now.isBefore(opens) && now.isBefore(closes);
  }

  @override
  List<Object?> get props => [
    eventId,
    relation,
    joinMode,
    waitlistPosition,
    confirmation,
    confirmationOpensAt,
    confirmationClosesAt,
    leaveIsLateWithdrawal,
    restriction,
  ];
}
