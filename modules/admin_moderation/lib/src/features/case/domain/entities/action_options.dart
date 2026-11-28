import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:equatable/equatable.dart';

/// One action the dialog offers for a case: its type and what it applies to.
final class ActionChoice extends Equatable {
  const ActionChoice({
    required this.type,
    required this.targetType,
    required this.targetId,
  });

  final CaseActionType type;
  final ReportTargetType targetType;
  final String targetId;

  @override
  List<Object?> get props => [type, targetType, targetId];
}

/// The action types valid for a case's target (BRQ-13 S2 step 1): the
/// content actions apply to the reported content, the account actions to
/// its owner. Restore is offered from an earlier action, `approve_event`
/// and `decline_event` by the event review (Story 202.6) and
/// `lift_automated_decision` from the automated decisions of the case
/// (Story 202.7).
abstract final class ActionOptions {
  /// The measures an S1 case can take at once (BRQ-13 S1 step 4).
  static const interimTypes = {
    CaseActionType.hideContent,
    CaseActionType.hideProfilePhoto,
    CaseActionType.suspend,
  };

  /// The choices for [target], content actions first. With [interim] only
  /// the types of an interim measure.
  static List<ActionChoice> forTarget(
    CaseTarget target, {
    bool interim = false,
  }) {
    final id = target.id;
    final owner = target.owner;
    final choices = <ActionChoice>[];
    if (id != null) {
      final content = switch (target.type) {
        ReportTargetType.event => const [
          CaseActionType.hideContent,
          CaseActionType.removeContent,
          CaseActionType.unpublishEvent,
          CaseActionType.cancelEvent,
        ],
        ReportTargetType.message || ReportTargetType.photo => const [
          CaseActionType.hideContent,
          CaseActionType.removeContent,
        ],
        ReportTargetType.invitation => const [CaseActionType.hideContent],
        ReportTargetType.avatar || ReportTargetType.coverPhoto => const [
          CaseActionType.hideProfilePhoto,
        ],
        ReportTargetType.user ||
        ReportTargetType.platform => const <CaseActionType>[],
      };
      for (final type in content) {
        choices.add(
          ActionChoice(type: type, targetType: target.type, targetId: id),
        );
      }
    }
    if (owner != null) {
      for (final type in const [
        CaseActionType.warn,
        CaseActionType.restrict,
        CaseActionType.suspend,
        CaseActionType.ban,
      ]) {
        choices.add(
          ActionChoice(
            type: type,
            targetType: ReportTargetType.user,
            targetId: owner.userId,
          ),
        );
      }
    }
    if (!interim) return choices;
    return [
      for (final choice in choices)
        if (interimTypes.contains(choice.type)) choice,
    ];
  }
}
