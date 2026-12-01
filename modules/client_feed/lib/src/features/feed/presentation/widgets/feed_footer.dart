import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The end of the list: a spinner while the next page loads, "Couldn't load
/// more events" with Retry after a failure, "That's all for now" at the end
/// of the feed (BRQ-03 A11).
class FeedFooter extends StatelessWidget {
  const FeedFooter({
    required this.hasNext,
    required this.isLoadingMore,
    required this.loadMoreFailed,
    required this.onLoadMore,
    this.onCreateEvent,
    super.key,
  });

  final bool hasNext;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  /// Asks for the next page; also the Retry.
  final VoidCallback onLoadMore;

  /// "Create an event" at the end of the feed (BRQ-03 A11); null hides it.
  final VoidCallback? onCreateEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!hasNext) {
      final onCreateEvent = this.onCreateEvent;
      return Column(
        spacing: KezinSpacing.spacing12,
        children: [
          Text(
            l10n.feedEnd,
            style: context.kezinText.bodyMedium?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
          if (onCreateEvent != null)
            KezinButton(
              label: l10n.feedCreateEvent,
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              expand: false,
              onPressed: onCreateEvent,
            ),
        ],
      );
    }
    if (loadMoreFailed) {
      return Column(
        spacing: KezinSpacing.spacing8,
        children: [
          Text(
            l10n.feedLoadMoreFailed,
            style: context.kezinText.bodyMedium?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
          KezinButton(
            label: l10n.feedRetry,
            type: KezinButtonType.outlined,
            size: KezinButtonSize.small,
            expand: false,
            onPressed: onLoadMore,
          ),
        ],
      );
    }
    return _LoadMoreTrigger(
      onLoadMore: isLoadingMore ? null : onLoadMore,
      child: const Center(
        child: KezinProgress(type: KezinProgressType.circular),
      ),
    );
  }
}

/// Asks for the next page once, when the list scrolls to its end and builds
/// this footer.
class _LoadMoreTrigger extends StatefulWidget {
  const _LoadMoreTrigger({required this.onLoadMore, required this.child});

  final VoidCallback? onLoadMore;
  final Widget child;

  @override
  State<_LoadMoreTrigger> createState() => _LoadMoreTriggerState();
}

class _LoadMoreTriggerState extends State<_LoadMoreTrigger> {
  @override
  void initState() {
    super.initState();
    final onLoadMore = widget.onLoadMore;
    if (onLoadMore != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) onLoadMore();
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
