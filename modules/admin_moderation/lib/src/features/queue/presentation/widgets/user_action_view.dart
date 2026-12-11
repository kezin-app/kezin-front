import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_registration/case_registration_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/extensions/registration_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Registers the `staff_report` case on [userId] as soon as it is shown
/// (category R16, a fixed description; no form) and calls [onOpened] with
/// the case id. A failure is shown with a retry and no action is sent
/// (BRQ-13 S3 step 2, Q12). Needs the `CaseRegistrationBloc` above it.
class UserActionView extends StatefulWidget {
  const UserActionView({
    required this.userId,
    required this.onOpened,
    super.key,
  });

  final String userId;
  final ValueChanged<String> onOpened;

  @override
  State<UserActionView> createState() => _UserActionViewState();
}

class _UserActionViewState extends State<UserActionView> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _register();
    }
  }

  void _register() => context.read<CaseRegistrationBloc>().add(
    CaseRegistrationSubmittedEvent(
      CaseRegistration(
        kind: CaseRegistrationKind.staffReport,
        targetType: ReportTargetType.user,
        targetId: widget.userId,
        categoryCode: 'R16',
        description: context.l10n.userActionCaseDescription,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CaseRegistrationBloc, CaseRegistrationState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final registered = state.registered;
        if (registered != null && state.status is SuccessStateStatus) {
          widget.onOpened(registered.caseId);
        }
      },
      builder: (context, state) {
        final failure = state.failure;
        if (failure == null) {
          return Center(
            child: KezinProgress(
              type: KezinProgressType.circular,
              semanticLabel: l10n.userActionLoading,
            ),
          );
        }
        return Center(
          child: KezinStateView(
            expandAction: false,
            type: failure is NoConnectionFailure
                ? KezinStateViewType.offline
                : KezinStateViewType.error,
            title: l10n.registerCaseErrorTitle,
            description: failure.registrationMessage(l10n),
            actionLabel: l10n.caseRetry,
            onAction: _register,
          ),
        );
      },
    );
  }
}
