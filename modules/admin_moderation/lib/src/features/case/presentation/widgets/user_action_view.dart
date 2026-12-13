import 'dart:async';

import 'package:admin_moderation/src/common/config/router/admin_moderation_router.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/back_to_queue_x.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_failure_text_x.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_action_dialog.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// Opens the action dialog for [userId]. Nothing is registered until the
/// moderator confirms an action (BRQ-13 4.3): then the staff case exists and
/// the screen is replaced by it. Cancelling returns to the profile. Support
/// is refused. Needs the `CaseActionBloc` above it.
class UserActionView extends StatefulWidget {
  const UserActionView({required this.userId, super.key});

  final String userId;

  @override
  State<UserActionView> createState() => _UserActionViewState();
}

class _UserActionViewState extends State<UserActionView> {
  @override
  void initState() {
    super.initState();
    context.read<CaseActionBloc>().add(const CaseActionUserStartedEvent());
  }

  Future<void> _act() async {
    await CaseActionDialog.show(
      context,
      userId: widget.userId,
      caseDescription: context.l10n.userActionCaseDescription,
    );
    if (!mounted) return;
    final state = context.read<CaseActionBloc>().state;
    final caseId = state.registeredCaseId;
    if (caseId == null) {
      // Cancelled: back to the profile the action was started from.
      // Read before leaving: this screen is gone afterwards.
      final opener = context.read<AdminPathOpener>();
      // Only this step closes: a case left open under it stays as it was.
      if (context.router.stack.length > 1) {
        context.router.pop();
      } else {
        context.backToQueue();
      }
      opener.switchTo(AdminUsersPaths.profileOf(widget.userId));
      return;
    }
    final l10n = context.l10n;
    final applied = state.applied;
    final failure = state.failure;
    KezinSnackbar.show(
      context,
      message: applied == null
          ? l10n.userActionNotApplied(failure?.actionMessage(l10n) ?? '')
          : l10n.caseActionApplied(applied.action.type.label(l10n)),
      tone: applied == null
          ? KezinSnackbarTone.error
          : KezinSnackbarTone.success,
    );
    unawaited(context.router.replace(AdminCaseRoute(caseId: caseId)));
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<CaseActionBloc, CaseActionState>(
        listenWhen: (previous, current) =>
            previous.canApply != current.canApply &&
            (current.canApply ?? false),
        listener: (context, state) => unawaited(_act()),
        builder: (context, state) => (state.canApply ?? true)
            ? const SizedBox.expand()
            : const Center(child: AdminNotAvailableState()),
      );
}
