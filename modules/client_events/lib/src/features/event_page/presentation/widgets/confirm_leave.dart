import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Dialog before leaving an event (BRQ-05 S5): leaving is irreversible
/// for the seat. Less than 2 h before the start it says that leaving now is
/// recorded privately as a late withdrawal (R9, [lateWithdrawal] comes from
/// the server); when the Organizer moved the event in the last 24 h it says
/// leaving has no impact (A8, AC12, [eventMoved]); a Private Event says that
/// the address, the list and the chat disappear at once (A11). Leaves the
/// event on Confirm.
Future<void> confirmLeave(
  BuildContext context, {
  required bool lateWithdrawal,
  required bool eventMoved,
  required bool isPrivate,
}) async {
  final l10n = context.l10n;
  final bloc = context.read<ParticipationBloc>();
  final consequence = switch ((lateWithdrawal, eventMoved)) {
    (true, _) => l10n.eventLeaveLateWithdrawal,
    (false, true) => l10n.eventLeaveNoImpact,
    _ => l10n.eventLeaveSeatFreed,
  };
  final confirmed = await KezinAlert.show<bool>(
    context,
    title: l10n.eventLeaveTitle,
    description: isPrivate
        ? '$consequence ${l10n.eventLeavePrivateNote}'
        : consequence,
    tone: KezinOverlayTone.warning,
    primaryAction: KezinOverlayAction<bool>(
      label: l10n.eventLeaveConfirm,
      value: true,
      destructive: true,
    ),
    secondaryAction: KezinOverlayAction<bool>(
      label: l10n.eventLeaveCancel,
      value: false,
    ),
  );
  if (confirmed ?? false) bloc.add(const ParticipationEvent.left());
}
