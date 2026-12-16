import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_not_found_failure.dart';
import 'package:client_events/src/features/event_page/domain/failures/event_page_rate_limited_failure.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The event page while it loads, or after it failed with [failure]:
/// "Event not found" with Back and no retry (BRQ-03 A8, BRQ-01 AC14, A20),
/// "Too many requests" and the offline state with Retry, any other error
/// with its message and Retry.
class EventPageLoadState extends StatelessWidget {
  const EventPageLoadState({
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
        title: l10n.eventPageLoadingTitle,
        description: l10n.eventPageLoadingDescription,
      );
    }
    if (failure is EventNotFoundFailure) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.empty,
        illustration: StatusIllustration.empty,
        title: l10n.eventPageNotFoundTitle,
        description: l10n.eventPageNotFoundDescription,
        primaryActionLabel: l10n.eventPageBack,
        onPrimaryAction: onBack,
      );
    }
    if (failure is EventPageRateLimitedFailure) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.error,
        illustration: StatusIllustration.error,
        title: l10n.eventPageRateLimitedTitle,
        description: l10n.eventPageRateLimitedDescription,
        primaryActionLabel: l10n.eventPageRetry,
        onPrimaryAction: onRetry,
        primaryActionLoading: retrying,
        secondaryActionLabel: l10n.eventPageBack,
        onSecondaryAction: onBack,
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
      title: offline ? l10n.eventPageOfflineTitle : l10n.eventPageErrorTitle,
      description: offline
          ? l10n.eventPageOfflineDescription
          : failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.eventPageRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
      secondaryActionLabel: l10n.eventPageBack,
      onSecondaryAction: onBack,
    );
  }
}
