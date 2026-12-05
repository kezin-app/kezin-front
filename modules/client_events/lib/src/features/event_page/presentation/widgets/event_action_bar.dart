import 'dart:async';

import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/reliability_restriction_notice.dart';
import 'package:client_events/src/features/event_page/domain/rules/resolve_event_action.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/attendance_count/attendance_count_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/widgets/confirm_leave.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The action area of the event page (BRQ-05 S1-S5, BRQ-01 A1): what the
/// viewer can do now, decided by [resolveEventAction]. Needs a
/// [ParticipationBloc] above it.
///
/// [onGuestAction] is the tap of a guest: the auth wall with the pending
/// action (BRQ-01 S2, AC4). [onAppeal] opens the appeal of the viewer's
/// reliability restriction (BRQ-05 R10).
class EventActionBar extends StatelessWidget {
  const EventActionBar({
    required this.event,
    required this.onGuestAction,
    required this.onAppeal,
    this.onShowQr,
    this.onScanQr,
    this.onCheckOff,
    this.clock = DateTime.now,
    super.key,
  });

  final EventPageDetail event;
  final VoidCallback onGuestAction;
  final ValueChanged<String> onAppeal;

  /// Opens the Organizer's QR code (Story 108.1); null while no screen is
  /// registered for it, and the button is not shown.
  final VoidCallback? onShowQr;

  /// Opens the in-app QR scanner (Story 108.2); null while no screen is
  /// registered for it, and the button is not shown.
  final VoidCallback? onScanQr;

  /// Opens «Кто был» (Story 108.4); null while no screen is registered for
  /// it, and neither the button nor the counters are shown.
  final VoidCallback? onCheckOff;

  /// The current time; replaced in tests.
  final DateTime Function() clock;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ParticipationBloc, ParticipationState>(
    builder: (context, state) {
      final action = resolveEventAction(
        event: event,
        mine: state.mine,
        now: clock(),
      );
      final onScanQr = this.onScanQr;
      final scanOffered =
          onScanQr != null &&
          isQrScanOffered(event: event, mine: state.mine, now: clock());
      if (action is EventActionNone && !scanOffered) {
        return const SizedBox.shrink();
      }
      return DecoratedBox(
        decoration: BoxDecoration(color: context.kezinColors.surface),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(KezinSpacing.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing12,
              children: [
                switch (action) {
                  EventActionJoin(:final isGuest, :final restriction) =>
                    _JoinArea(
                      loading: state.running == ParticipationAction.join,
                      restriction: restriction,
                      onPressed: isGuest
                          ? onGuestAction
                          : () => context.read<ParticipationBloc>().add(
                              ParticipationEvent.joinPressed(
                                categoryId: event.categoryId,
                                eventType: event.eventType,
                              ),
                            ),
                      onAppeal: onAppeal,
                    ),
                  EventActionJoinWaitlist(:final isGuest) => _WaitlistArea(
                    loading: state.running == ParticipationAction.joinWaitlist,
                    onPressed: isGuest
                        ? onGuestAction
                        : () => context.read<ParticipationBloc>().add(
                            const ParticipationEvent.waitlistJoinPressed(),
                          ),
                  ),
                  EventActionRestricted() => _StatusText(
                    text: _restrictedText(context, event.restrictionLabel),
                  ),
                  EventActionRequested(:final restriction) => _RequestedArea(
                    loading: state.running == ParticipationAction.cancelRequest,
                    restriction: restriction,
                    onCancel: () => context.read<ParticipationBloc>().add(
                      const ParticipationEvent.requestCancelled(),
                    ),
                    onAppeal: onAppeal,
                  ),
                  EventActionWaitlisted(:final position) => _WaitlistedArea(
                    position: position,
                    loading: state.running == ParticipationAction.leaveWaitlist,
                    onLeave: () => context.read<ParticipationBloc>().add(
                      const ParticipationEvent.waitlistLeft(),
                    ),
                  ),
                  EventActionGoing(
                    :final canConfirm,
                    :final isConfirmed,
                    :final needsReconfirm,
                    :final canLeave,
                  ) =>
                    _GoingArea(
                      canConfirm: canConfirm,
                      isConfirmed: isConfirmed,
                      needsReconfirm: needsReconfirm,
                      canLeave: canLeave,
                      loading: state.running == ParticipationAction.confirm,
                      leaving: state.running == ParticipationAction.leave,
                      onConfirm: () => context.read<ParticipationBloc>().add(
                        const ParticipationEvent.confirmed(),
                      ),
                      onLeave: () => unawaited(
                        confirmLeave(
                          context,
                          lateWithdrawal:
                              state.mine?.leaveIsLateWithdrawal ?? false,
                          eventMoved: needsReconfirm,
                          isPrivate: event.eventType == 'private',
                        ),
                      ),
                    ),
                  EventActionOrganizer(:final attendance) => _OrganizerArea(
                    eventId: event.eventId,
                    attendance: attendance,
                    onShowQr: onShowQr,
                    onCheckOff: onCheckOff,
                  ),
                  EventActionNone() => const SizedBox.shrink(),
                },
                if (scanOffered)
                  KezinButton(
                    label: context.l10n.eventActionScanQr,
                    type: KezinButtonType.secondary,
                    onPressed: onScanQr,
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

String _restrictedText(BuildContext context, String? label) => label == null
    ? context.l10n.eventActionRestricted
    : context.l10n.eventActionRestrictedWith(label);

class _StatusText extends StatelessWidget {
  const _StatusText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.kezinTextEmphasized.titleMedium.copyWith(
        color: context.kezinColors.onSurface,
      ),
    ),
  );
}

/// The viewer's reliability restriction: the reason and, when it can be
/// appealed, "Appeal" (BRQ-05 A3, R10).
class _RestrictionNotice extends StatelessWidget {
  const _RestrictionNotice({required this.restriction, required this.onAppeal});

  final ReliabilityRestrictionNotice restriction;
  final ValueChanged<String> onAppeal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Text(
          l10n.eventActionRestrictionNotice(restriction.reason),
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurfaceVariant,
          ),
        ),
        if (restriction.appealable)
          KezinButton(
            label: l10n.eventActionAppeal,
            type: KezinButtonType.text,
            onPressed: () => onAppeal(restriction.decisionId),
          ),
      ],
    );
  }
}

/// "Request sent" with "Cancel request" (BRQ-05 S2 steps 1 and 3); under the
/// reliability restriction the reason and "Appeal" too (A3, R10).
class _RequestedArea extends StatelessWidget {
  const _RequestedArea({
    required this.loading,
    required this.restriction,
    required this.onCancel,
    required this.onAppeal,
  });

  final bool loading;
  final ReliabilityRestrictionNotice? restriction;
  final VoidCallback onCancel;
  final ValueChanged<String> onAppeal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final restriction = this.restriction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        _StatusText(text: l10n.eventActionRequested),
        if (restriction != null)
          _RestrictionNotice(restriction: restriction, onAppeal: onAppeal),
        KezinButton(
          label: l10n.eventActionCancelRequest,
          type: KezinButtonType.outlined,
          loading: loading,
          onPressed: onCancel,
        ),
      ],
    );
  }
}

class _JoinArea extends StatelessWidget {
  const _JoinArea({
    required this.loading,
    required this.restriction,
    required this.onPressed,
    required this.onAppeal,
  });

  final bool loading;
  final ReliabilityRestrictionNotice? restriction;
  final VoidCallback onPressed;
  final ValueChanged<String> onAppeal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final restriction = this.restriction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        if (restriction != null)
          _RestrictionNotice(restriction: restriction, onAppeal: onAppeal),
        KezinButton(
          label: l10n.eventActionJoin,
          loading: loading,
          onPressed: onPressed,
        ),
      ],
    );
  }
}

/// The waitlist place with its position and "Leave waitlist" (BRQ-05 S3).
/// "You are going" with "I'm coming" inside the 24 h window (BRQ-05 S4,
/// R7), "Confirmed" once given, and a request to confirm again after the
/// Organizer changed date, time or place (A8).
class _GoingArea extends StatelessWidget {
  const _GoingArea({
    required this.canConfirm,
    required this.isConfirmed,
    required this.needsReconfirm,
    required this.canLeave,
    required this.loading,
    required this.leaving,
    required this.onConfirm,
    required this.onLeave,
  });

  final bool canLeave;
  final bool leaving;
  final VoidCallback onLeave;
  final bool canConfirm;
  final bool isConfirmed;
  final bool needsReconfirm;
  final bool loading;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        _StatusText(
          text: isConfirmed
              ? l10n.eventActionGoingConfirmed
              : l10n.eventActionGoing,
        ),
        if (needsReconfirm)
          Text(
            l10n.eventActionReconfirmHint,
            textAlign: TextAlign.center,
            style: context.kezinText.bodyMedium?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
        if (canConfirm)
          KezinButton(
            label: needsReconfirm
                ? l10n.eventActionReconfirm
                : l10n.eventActionConfirm,
            loading: loading,
            onPressed: onConfirm,
          ),
        if (canLeave)
          KezinButton(
            label: l10n.eventActionLeave,
            type: KezinButtonType.text,
            loading: leaving,
            onPressed: onLeave,
          ),
      ],
    );
  }
}

class _WaitlistedArea extends StatelessWidget {
  const _WaitlistedArea({
    required this.position,
    required this.loading,
    required this.onLeave,
  });

  final int? position;
  final bool loading;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final position = this.position;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        _StatusText(
          text: position == null
              ? l10n.eventActionWaitlisted
              : l10n.eventActionWaitlistedPosition(position),
        ),
        KezinButton(
          label: l10n.eventActionLeaveWaitlist,
          type: KezinButtonType.outlined,
          loading: loading,
          onPressed: onLeave,
        ),
      ],
    );
  }
}

class _WaitlistArea extends StatelessWidget {
  const _WaitlistArea({required this.loading, required this.onPressed});

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Text(
          l10n.eventActionFullHint,
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurfaceVariant,
          ),
        ),
        KezinButton(
          label: l10n.eventActionJoinWaitlist,
          loading: loading,
          onPressed: onPressed,
        ),
      ],
    );
  }
}

/// The Organizer's attendance actions (BRQ-06 S1, S2, R2, R8): the counters
/// once «Кто был» is open, "Show QR" inside the window of the code (outside it
/// the window is explained instead) and «Кто был» while the attendance module
/// registers its screen.
class _OrganizerArea extends StatelessWidget {
  const _OrganizerArea({
    required this.eventId,
    required this.attendance,
    required this.onShowQr,
    required this.onCheckOff,
  });

  final String eventId;
  final OrganizerAttendance attendance;
  final VoidCallback? onShowQr;
  final VoidCallback? onCheckOff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onShowQr = this.onShowQr;
    final onCheckOff = this.onCheckOff;
    final checkOffOpen = attendance.checkOff != CheckOffAvailability.notYet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        if (checkOffOpen && onCheckOff != null)
          BlocProvider(
            key: ValueKey('attendance-count-$eventId'),
            create: (context) =>
                context.di<AttendanceCountBloc>(param1: eventId)
                  ..add(const AttendanceCountEvent.started()),
            child: const _AttendanceCountLine(),
          ),
        if (attendance.qr == QrAvailability.offered)
          if (onShowQr != null)
            KezinButton(label: l10n.eventActionShowQr, onPressed: onShowQr)
          else
            const SizedBox.shrink()
        else
          Text(
            l10n.eventActionQrWindow,
            textAlign: TextAlign.center,
            style: context.kezinText.bodyMedium?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
        if (checkOffOpen && onCheckOff != null)
          KezinButton(
            label: l10n.eventActionCheckOff,
            type: KezinButtonType.secondary,
            onPressed: onCheckOff,
          ),
      ],
    );
  }
}

/// «Отмечено N из M», «Пришли N из M» or «Явка не отмечена»: never a percent
/// (BRQ-06 R8, AC15).
class _AttendanceCountLine extends StatelessWidget {
  const _AttendanceCountLine();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<AttendanceCountBloc, AttendanceCountState>(
      builder: (context, state) {
        final count = state.count;
        if (count == null) return const SizedBox.shrink();
        return KezinAttendanceSummary(
          title: count.isNotRecorded
              ? l10n.eventAttendanceNotRecorded
              : count.isClosed
              ? l10n.eventAttendanceCame(count.marked, count.total)
              : l10n.eventAttendanceMarked(count.marked, count.total),
        );
      },
    );
  }
}
