import 'package:client_events/src/common/invitations/domain/entities/invitation_candidate.dart';
import 'package:client_events/src/common/invitations/domain/entities/invitation_quota.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/invite_users/invite_users_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The body of the invite screen: quota or restriction, the search field, the
/// found people with check boxes and the send button. Needs an
/// [InviteUsersBloc] above it.
class InviteUsersView extends StatelessWidget {
  const InviteUsersView({required this.onAppeal, super.key});

  /// Opens the appeal of the inviting restriction (A6, AC8).
  final ValueChanged<String> onAppeal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<InviteUsersBloc, InviteUsersState>(
      builder: (context, state) {
        final quota = state.quota;
        final cooldown = quota?.cooldown;
        final canInvite = quota != null && quota.canInvite;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(KezinSpacing.spacing16),
                children: [
                  if (cooldown != null)
                    _CooldownNotice(cooldown: cooldown, onAppeal: onAppeal)
                  else if (quota != null)
                    _QuotaNotice(quota: quota)
                  else if (state.quotaFailure != null)
                    KezinButton(
                      label: l10n.privateLinkRetry,
                      type: KezinButtonType.text,
                      onPressed: () => context.read<InviteUsersBloc>().add(
                        const InviteUsersEvent.started(),
                      ),
                    ),
                  const SizedBox(height: KezinSpacing.spacing16),
                  KezinTextField(
                    label: l10n.inviteSearchLabel,
                    placeholder: l10n.inviteSearchPlaceholder,
                    helperText: l10n.inviteSearchHelper,
                    showClearButton: true,
                    availability: cooldown == null
                        ? KezinFieldAvailability.enabled
                        : KezinFieldAvailability.disabled,
                    onChanged: (value) => context.read<InviteUsersBloc>().add(
                      InviteUsersEvent.queryChanged(value),
                    ),
                  ),
                  const SizedBox(height: KezinSpacing.spacing8),
                  if (state.searchFailure != null)
                    Text(l10n.privateLinkErrorGeneric)
                  else if (state.query.trim().isNotEmpty &&
                      !state.searching &&
                      state.candidates.isEmpty)
                    Text(
                      l10n.inviteNobodyFound,
                      style: context.kezinText.bodyMedium?.copyWith(
                        color: context.kezinColors.onSurfaceVariant,
                      ),
                    )
                  else
                    for (final candidate in state.candidates)
                      _CandidateRow(
                        candidate: candidate,
                        selected: state.selected.contains(candidate.userId),
                        enabled: canInvite && candidate.selectable,
                      ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(color: context.kezinColors.surface),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(KezinSpacing.spacing16),
                  child: KezinButton(
                    label: state.selected.isEmpty
                        ? l10n.inviteSend
                        : l10n.inviteSendCount(state.selected.length),
                    loading: state.sending,
                    onPressed: canInvite && state.selected.isNotEmpty
                        ? () => context.read<InviteUsersBloc>().add(
                            const InviteUsersEvent.sendPressed(),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuotaNotice extends StatelessWidget {
  const _QuotaNotice({required this.quota});

  final InvitationQuota quota;

  @override
  Widget build(BuildContext context) => Text(
    quota.remainingToday > 0
        ? context.l10n.inviteRemaining(quota.remainingToday, quota.dailyLimit)
        : context.l10n.inviteNoneLeft(quota.dailyLimit),
    style: context.kezinText.bodyMedium?.copyWith(
      color: context.kezinColors.onSurfaceVariant,
    ),
  );
}

class _CooldownNotice extends StatelessWidget {
  const _CooldownNotice({required this.cooldown, required this.onAppeal});

  final InvitationCooldown cooldown;
  final ValueChanged<String> onAppeal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final until = almatyWallTime(cooldown.until);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing8,
      children: [
        Text(
          l10n.inviteRestricted,
          style: context.kezinTextEmphasized.titleMedium.copyWith(
            color: context.kezinColors.onSurface,
          ),
        ),
        Text(
          cooldown.reason,
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurfaceVariant,
          ),
        ),
        Text(
          l10n.inviteRestrictedUntil(until),
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurfaceVariant,
          ),
        ),
        if (cooldown.appealable)
          KezinButton(
            label: l10n.eventActionAppeal,
            type: KezinButtonType.outlined,
            onPressed: () => onAppeal(cooldown.decisionId),
          ),
      ],
    );
  }
}

class _CandidateRow extends StatelessWidget {
  const _CandidateRow({
    required this.candidate,
    required this.selected,
    required this.enabled,
  });

  final InvitationCandidate candidate;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final url = candidate.avatarUrl;
    return Row(
      spacing: KezinSpacing.spacing12,
      children: [
        KezinAvatar(
          name: candidate.displayName,
          image: resolveMediaImage(url),
          excludeFromSemantics: true,
        ),
        Expanded(
          child: KezinCheckbox(
            selection: selected
                ? KezinCheckboxSelection.checked
                : KezinCheckboxSelection.unchecked,
            label: candidate.displayName,
            description: candidate.alreadyMember
                ? l10n.inviteAlreadyGoing
                : candidate.alreadyInvited
                ? l10n.inviteAlreadyInvited
                : null,
            availability: enabled
                ? KezinFieldAvailability.enabled
                : KezinFieldAvailability.disabled,
            onChanged: (_) => context.read<InviteUsersBloc>().add(
              InviteUsersEvent.toggled(candidate.userId),
            ),
          ),
        ),
      ],
    );
  }
}
