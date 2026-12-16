import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The answer page of a screen that reads one thing: loading, offline or
/// error with Retry.
class SafetyLoadState extends StatelessWidget {
  const SafetyLoadState({
    required this.onRetry,
    this.failure,
    this.retrying = false,
    super.key,
  });

  final Failure? failure;
  final VoidCallback onRetry;

  /// Retry is running: the error stays and its button shows the load.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.loading,
        title: l10n.safetyLoadingTitle,
        description: l10n.reportFormLoadingDescription,
      );
    }
    final offline = failure is NoConnectionFailure;
    return KezinAnswerPage(
      status: offline
          ? KezinAnswerPageStatus.offline
          : KezinAnswerPageStatus.error,
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline ? l10n.reportFormOfflineTitle : l10n.safetyErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.reportFormRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
    );
  }
}
