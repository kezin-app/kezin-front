import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The session check failed, so it is not known whether a staff member is
/// signed in: the page offers to check again, never to sign in.
class SessionErrorPage extends StatelessWidget {
  const SessionErrorPage({required this.failure, super.key});

  final Failure failure;

  @override
  Widget build(BuildContext context) => AdminPageTitle(
    title: context.l10n.sessionLoadFailureTitle,
    child: ColoredBox(
      color: context.kezinColors.surface,
      child: AdminAnswerPageFrame(
        child: KezinAnswerPage(
          status: failure is NoConnectionFailure
              ? KezinAnswerPageStatus.offline
              : KezinAnswerPageStatus.error,
          illustration: failure is NoConnectionFailure
              ? StatusIllustration.offline
              : StatusIllustration.error,
          title: context.l10n.sessionLoadFailureTitle,
          description: failure.messageTextOrDefault(context),
          primaryActionLabel: context.l10n.retry,
          onPrimaryAction: () => context.read<StaffSessionBloc>().add(
            const StaffSessionEvent.checkRequested(),
          ),
        ),
      ),
    ),
  );
}
