import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/common/invitations/presentation/extensions/invitation_failure_text_x.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/private_invite/private_invite_bloc.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/sharing_state_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The body of a private link page: loading, "Invitation no longer valid",
/// "Event cancelled", an error, or the restricted view with "Join". Needs a
/// `PrivateInviteBloc` above it.
class PrivateInviteView extends StatelessWidget {
  const PrivateInviteView({
    required this.onJoin,
    required this.onBack,
    super.key,
  });

  final VoidCallback onJoin;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PrivateInviteBloc, PrivateInviteState>(
      builder: (context, state) {
        if (state.loading && state.loadFailure == null) {
          return const Center(
            child: KezinProgress(type: KezinProgressType.circular),
          );
        }
        if (state.invalid) {
          return SharingStateView(
            illustration: StatusIllustration.serverError,
            title: l10n.privateInviteInvalidTitle,
            description: l10n.privateInviteInvalidDescription,
            actionLabel: l10n.eventPageBack,
            onAction: onBack,
          );
        }
        final loadFailure = state.loadFailure;
        if (loadFailure != null) {
          return SharingStateView(
            illustration: loadFailure is NoConnectionFailure
                ? StatusIllustration.offline
                : StatusIllustration.serverError,
            title: l10n.privateLinkLoadErrorTitle,
            description: loadFailure.invitationMessage(context),
            actionLabel: l10n.privateLinkRetry,
            actionLoading: state.loading,
            onAction: () => context.read<PrivateInviteBloc>().add(
              const PrivateInviteEvent.started(),
            ),
          );
        }
        final preview = state.preview;
        if (preview is PrivateLinkPreviewCancelled || state.cancelledOnJoin) {
          return SharingStateView(
            title: l10n.privateInviteCancelledTitle,
            description: l10n.privateInviteCancelledDescription,
            actionLabel: l10n.eventPageBack,
            onAction: onBack,
          );
        }
        if (preview is! PrivateLinkPreviewActive) return const SizedBox();
        final start = almatyWallTime(preview.startAt);
        return ListView(
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KezinStatusLabel(label: l10n.privateInvitePrivate),
            ),
            const SizedBox(height: KezinSpacing.spacing12),
            Text(
              preview.title,
              style: context.kezinTextEmphasized.headlineSmall.copyWith(
                color: context.kezinColors.onSurface,
              ),
            ),
            const SizedBox(height: KezinSpacing.spacing12),
            Text(
              l10n.privateInviteWhen(start, start),
              style: context.kezinText.bodyLarge?.copyWith(
                color: context.kezinColors.onSurface,
              ),
            ),
            const SizedBox(height: KezinSpacing.spacing8),
            Text(
              l10n.privateInviteOrganizer(preview.organizerName),
              style: context.kezinText.bodyMedium?.copyWith(
                color: context.kezinColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: KezinSpacing.spacing8),
            Text(
              l10n.privateInviteHidden,
              style: context.kezinText.bodyMedium?.copyWith(
                color: context.kezinColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: KezinSpacing.spacing24),
            KezinButton(
              label: l10n.privateInviteJoin,
              loading: state.joining,
              onPressed: onJoin,
            ),
          ],
        );
      },
    );
  }
}
