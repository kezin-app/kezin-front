import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/presentation/blocs/staff_web_push/staff_web_push_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// On the alerts screen: says that browser notifications are off and how to
/// turn them on (BRQ-13 A2). The list and the badge work either way. The
/// browser blocks the prompt once denied, so then only the browser settings
/// help; when the staff member just closed the explanation, the notice
/// offers "Allow notifications".
class StaffWebPushNotice extends StatelessWidget {
  const StaffWebPushNotice({super.key, this.bloc});

  /// A bloc to use instead of the one of the service locator (tests).
  final StaffWebPushBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final push = bloc ?? sl<StaffWebPushBloc>();
    return BlocBuilder<StaffWebPushBloc, StaffWebPushState>(
      bloc: push,
      builder: (context, state) {
        final l10n = context.l10n;
        final (message, canAllow) = switch (state.status) {
          WebPushStatus.unsupported => (l10n.webPushOffUnsupported, false),
          WebPushStatus.denied => (l10n.webPushOffDenied, false),
          WebPushStatus.dismissed => (l10n.webPushOffDismissed, true),
          WebPushStatus.failed => (l10n.webPushOffFailed, true),
          _ => (null, false),
        };
        if (message == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            KezinSpacing.spacing24,
            KezinSpacing.spacing24,
            KezinSpacing.spacing24,
            KezinSpacing.spacing0,
          ),
          child: KezinBanner(
            title: l10n.webPushOffTitle,
            message: message,
            // While the prompt or the registration runs the button stays
            // and shows it; it does not disappear.
            primaryActionLabel: canAllow
                ? (state.status == WebPushStatus.failed
                      ? l10n.webPushTryAgain
                      : l10n.webPushAllow)
                : null,
            onPrimaryAction: canAllow
                ? () => push.add(const StaffWebPushAllowedEvent())
                : null,
            primaryActionLoading: state.busy,
          ),
        );
      },
    );
  }
}
