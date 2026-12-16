import 'dart:async';

import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/private_link/private_link_bloc.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/private_link_card.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/private_link_limits_form.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/sharing_state_view.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The body of the private link screen: loading, error, "no link yet" and the
/// link with its limits. Needs a [PrivateLinkBloc] above it.
class PrivateLinkView extends StatelessWidget {
  const PrivateLinkView({this.share, super.key});

  /// The OS share sheet; replaced in tests.
  final SystemShare? share;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PrivateLinkBloc, PrivateLinkState>(
      builder: (context, state) {
        if (state.loading && state.loadFailure == null) {
          return const Center(
            child: KezinProgress(type: KezinProgressType.circular),
          );
        }
        if (state.loadFailure != null) {
          return SharingStateView(
            illustration: StatusIllustration.serverError,
            title: l10n.privateLinkLoadErrorTitle,
            description: l10n.privateLinkLoadErrorDescription,
            actionLabel: l10n.privateLinkRetry,
            actionLoading: state.loading,
            onAction: () => context.read<PrivateLinkBloc>().add(
              const PrivateLinkEvent.started(),
            ),
          );
        }
        final link = state.link;
        if (link == null) {
          return SharingStateView(
            title: l10n.privateLinkEmptyTitle,
            description: l10n.privateLinkEmptyDescription,
            actionLabel: l10n.privateLinkCreate,
            actionLoading: state.running == PrivateLinkAction.create,
            onAction: () => context.read<PrivateLinkBloc>().add(
              const PrivateLinkEvent.createPressed(),
            ),
          );
        }
        return _LinkBody(link: link, state: state, share: share);
      },
    );
  }
}

class _LinkBody extends StatelessWidget {
  const _LinkBody({required this.link, required this.state, this.share});

  final PrivateLink link;
  final PrivateLinkState state;
  final SystemShare? share;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PrivateLinkBloc>();
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        PrivateLinkCard(
          link: link,
          onCopy: () => unawaited(_copy(context)),
          onShare: () => unawaited(_share(context)),
        ),
        const SizedBox(height: KezinSpacing.spacing24),
        PrivateLinkLimitsForm(
          // A new link or saved limits rebuild the fields.
          key: ValueKey(link),
          link: link,
          saving: state.running == PrivateLinkAction.saveLimits,
          onSave: (limits) => bloc.add(PrivateLinkEvent.limitsSaved(limits)),
        ),
        const SizedBox(height: KezinSpacing.spacing24),
        KezinButton(
          label: l10n.privateLinkRegenerate,
          type: KezinButtonType.outlined,
          loading: state.running == PrivateLinkAction.regenerate,
          onPressed: () => unawaited(
            _confirm(
              context,
              title: l10n.privateLinkRegenerateTitle,
              description: l10n.privateLinkRegenerateDescription,
              confirmLabel: l10n.privateLinkRegenerate,
              event: const PrivateLinkEvent.regenerated(),
            ),
          ),
        ),
        const SizedBox(height: KezinSpacing.spacing12),
        KezinButton(
          label: l10n.privateLinkRevoke,
          type: KezinButtonType.text,
          tone: KezinActionTone.destructive,
          loading: state.running == PrivateLinkAction.revoke,
          onPressed: () => unawaited(
            _confirm(
              context,
              title: l10n.privateLinkRevokeTitle,
              description: l10n.privateLinkRevokeDescription,
              confirmLabel: l10n.privateLinkRevoke,
              event: const PrivateLinkEvent.revoked(),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _copy(BuildContext context) async {
    final message = context.l10n.privateLinkCopied;
    await Clipboard.setData(ClipboardData(text: link.url));
    if (!context.mounted) return;
    KezinSnackbar.show(context, message: message);
  }

  Future<void> _share(BuildContext context) =>
      (share ?? context.di<SystemShare>()).share(text: link.url);

  /// A Dialog confirms; the old link stops working at once (BRQ-07 S3 step 4,
  /// AC6).
  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String description,
    required String confirmLabel,
    required PrivateLinkEvent event,
  }) async {
    final bloc = context.read<PrivateLinkBloc>();
    final confirmed = await KezinAlert.show<bool>(
      context,
      title: title,
      description: description,
      tone: KezinOverlayTone.warning,
      primaryAction: KezinOverlayAction<bool>(
        label: confirmLabel,
        value: true,
      ),
      secondaryAction: KezinOverlayAction<bool>(
        label: context.l10n.privateLinkCancel,
        value: false,
      ),
    );
    if (confirmed ?? false) bloc.add(event);
  }
}
