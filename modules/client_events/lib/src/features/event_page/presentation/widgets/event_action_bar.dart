import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/reliability_restriction_notice.dart';
import 'package:client_events/src/features/event_page/domain/rules/resolve_event_action.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    this.clock = DateTime.now,
    super.key,
  });

  final EventPageDetail event;
  final VoidCallback onGuestAction;
  final ValueChanged<String> onAppeal;

  /// Opens the Organizer's QR code (Story 108.1); null while no screen is
  /// registered for it, and the button is not shown.
  final VoidCallback? onShowQr;

  /// The current time; replaced in tests.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ParticipationBloc, ParticipationState>(
        builder: (context, state) {
          final action = resolveEventAction(
            event: event,
            mine: state.mine,
            now: clock(),
          );
          if (action is EventActionNone) return const SizedBox.shrink();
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
                        loading:
                            state.running == ParticipationAction.joinWaitlist,
                        onPressed: isGuest
                            ? onGuestAction
                            : () => context.read<ParticipationBloc>().add(
                                const ParticipationEvent.waitlistJoinPressed(),
                              ),
                      ),
                      EventActionRestricted() => _StatusText(
                        text: _restrictedText(context, event.restrictionLabel),
                      ),
                      EventActionRequested() => _StatusText(
                        text: context.l10n.eventActionRequested,
                      ),
                      EventActionWaitlisted(:final position) => _StatusText(
                        text: position == null
                            ? context.l10n.eventActionWaitlisted
                            : context.l10n.eventActionWaitlistedPosition(
                                position,
                              ),
                      ),
                      EventActionGoing() => _StatusText(
                        text: context.l10n.eventActionGoing,
                      ),
                      EventActionOrganizer(:final attendance) => _OrganizerArea(
                        attendance: attendance,
                        onShowQr: onShowQr,
                      ),
                      EventActionNone() => const SizedBox.shrink(),
                    },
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
        if (restriction != null) ...[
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
        KezinButton(
          label: l10n.eventActionJoin,
          loading: loading,
          onPressed: onPressed,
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

/// The Organizer's attendance actions (BRQ-06 S1, R2): "Show QR" inside the
/// window of the code; outside it the window is explained instead.
class _OrganizerArea extends StatelessWidget {
  const _OrganizerArea({required this.attendance, required this.onShowQr});

  final OrganizerAttendance attendance;
  final VoidCallback? onShowQr;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onShowQr = this.onShowQr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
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
      ],
    );
  }
}
