import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The feed while page 1 loads, or after it failed with [failure]: the
/// offline state with no cache (BRQ-03 A3), "Too many requests" for a guest
/// over the limit (A7), any other error with its message; all with Retry.
class FeedLoadState extends StatelessWidget {
  const FeedLoadState({
    required this.onRetry,
    this.failure,
    this.retrying = false,
    super.key,
  });

  final Failure? failure;
  final VoidCallback onRetry;

  /// Retry runs: the error stays and its button shows the loading state.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.loading,
        title: l10n.feedLoadingTitle,
        description: l10n.feedLoadingDescription,
      );
    }
    if (failure is FeedRateLimitedFailure) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.error,
        illustration: StatusIllustration.error,
        title: l10n.feedRateLimitedTitle,
        description: l10n.feedRateLimitedDescription,
        primaryActionLabel: l10n.feedRetry,
        onPrimaryAction: onRetry,
        primaryActionLoading: retrying,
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
      title: offline ? l10n.feedOfflineTitle : l10n.feedErrorTitle,
      description: offline
          ? l10n.feedOfflineDescription
          : failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.feedRetry,
      onPrimaryAction: onRetry,
      primaryActionLoading: retrying,
    );
  }
}
