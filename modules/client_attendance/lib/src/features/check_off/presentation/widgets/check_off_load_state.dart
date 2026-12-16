import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// «Кто был» while it loads, or after it failed with [failure]: a refusal
/// (not the Organizer, not open yet, not available) or the offline and error
/// states with Retry.
class CheckOffLoadState extends StatelessWidget {
  const CheckOffLoadState({
    required this.onRetry,
    required this.onBack,
    this.failure,
    this.retrying = false,
    super.key,
  });

  final Failure? failure;

  /// Retry runs: the error stays and its Retry button shows its loading
  /// state.
  final bool retrying;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.loading,
        title: l10n.checkOffLoadingTitle,
        description: l10n.checkOffLoadingDescription,
      );
    }
    if (failure is AttendanceFailure) {
      final notOpen = failure.reason == AttendanceFailureReason.checkOffNotOpen;
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.empty,
        illustration: StatusIllustration.empty,
        title: notOpen
            ? l10n.checkOffNotOpenTitle
            : l10n.checkOffUnavailableTitle,
        description: notOpen
            ? l10n.checkOffNotOpenDescription
            : l10n.checkOffUnavailableDescription,
        primaryActionLabel: l10n.checkOffBack,
        onPrimaryAction: onBack,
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
      title: offline ? l10n.checkOffOfflineTitle : l10n.checkOffErrorTitle,
      description: offline
          ? l10n.checkOffOfflineDescription
          : failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.checkOffRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
      secondaryActionLabel: l10n.checkOffBack,
      onSecondaryAction: onBack,
    );
  }
}
