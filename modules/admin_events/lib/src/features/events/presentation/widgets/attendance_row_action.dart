import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/event_attendance.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The control of a participant's row: "Add record" without a record,
/// "Remove record" with one. Only an editable tab has it; the Organizer's
/// automatic record never does (A22).
class AttendanceRowAction extends StatelessWidget {
  const AttendanceRowAction({
    required this.participant,
    required this.onCorrect,
    super.key,
  });

  final AttendanceParticipant participant;
  final ValueChanged<AttendanceCorrectionAction> onCorrect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = participant.person.isDeleted
        ? l10n.eventsDeletedUser
        : participant.person.displayName;
    final adding = participant.record == null;
    final action = adding
        ? AttendanceCorrectionAction.add
        : AttendanceCorrectionAction.remove;
    return KezinButton(
      label: adding ? l10n.attendanceAdd : l10n.attendanceRemove,
      type: KezinButtonType.outlined,
      size: KezinButtonSize.small,
      expand: false,
      semanticLabel: adding
          ? l10n.attendanceAddSemantics(name)
          : l10n.attendanceRemoveSemantics(name),
      onPressed: () => onCorrect(action),
    );
  }
}
