import 'package:client_attendance/src/common/domain/failures/attendance_failure.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The QR screen while it loads, or after it failed with [failure]: a
/// refusal ("not available", for the Organizer of a published event only) or
/// the offline and error states with Retry.
class EventQrLoadState extends StatelessWidget {
  const EventQrLoadState({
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
        title: l10n.eventQrLoadingTitle,
        description: l10n.eventQrLoadingDescription,
      );
    }
    if (failure is AttendanceFailure) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.empty,
        illustration: StatusIllustration.empty,
        title: l10n.eventQrUnavailableTitle,
        description: l10n.eventQrUnavailableDescription,
        primaryActionLabel: l10n.eventQrBack,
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
      title: offline ? l10n.eventQrOfflineTitle : l10n.eventQrErrorTitle,
      description: offline
          ? l10n.eventQrOfflineDescription
          : failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.eventQrRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
      secondaryActionLabel: l10n.eventQrBack,
      onSecondaryAction: onBack,
    );
  }
}
