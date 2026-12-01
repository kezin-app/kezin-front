import 'dart:async';

import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/presentation/blocs/staff_web_push/staff_web_push_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Browser notifications for the signed-in staff member (BRQ-13 A2, user
/// decision 2026-11-27): when the shell opens it reads the browser
/// permission (never asking before sign-in) and registers this browser. A
/// browser that was not asked yet gets the explanation in a Dialog once;
/// "Allow notifications" opens the browser prompt. It shows [child]
/// unchanged and provides the [StaffWebPushBloc] below it, so the shell can
/// unregister the token before an explicit sign-out.
class StaffWebPushSync extends StatefulWidget {
  const StaffWebPushSync({required this.child, super.key, this.bloc});

  final Widget child;

  /// A bloc to use instead of the one of the service locator (tests).
  final StaffWebPushBloc? bloc;

  @override
  State<StaffWebPushSync> createState() => _StaffWebPushSyncState();
}

class _StaffWebPushSyncState extends State<StaffWebPushSync> {
  late final StaffWebPushBloc _bloc = widget.bloc ?? sl<StaffWebPushBloc>();

  @override
  void initState() {
    super.initState();
    _bloc.add(const StaffWebPushStartedEvent());
  }

  Future<void> _explain(BuildContext context) async {
    final l10n = context.l10n;
    final allow = await KezinAlert.show<bool>(
      context,
      title: l10n.webPushPromptTitle,
      description: l10n.webPushPromptDescription,
      primaryAction: KezinOverlayAction(
        label: l10n.webPushAllow,
        value: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: l10n.webPushNotNow,
        value: false,
      ),
    );
    _bloc.add(
      (allow ?? false)
          ? const StaffWebPushAllowedEvent()
          : const StaffWebPushDismissedEvent(),
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider<StaffWebPushBloc>.value(
    value: _bloc,
    child: BlocListener<StaffWebPushBloc, StaffWebPushState>(
      listenWhen: (previous, current) =>
          current.status == WebPushStatus.needsPrompt &&
          previous.answers != current.answers,
      listener: (context, state) => unawaited(_explain(context)),
      child: widget.child,
    ),
  );
}
