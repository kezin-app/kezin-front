import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The end of the list: a spinner while the next page loads, "Couldn't load
/// more events" with Retry after a failure, the callout "That's all for now"
/// with "Create an event" at the end of the feed (BRQ-03 A11).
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
      return DsCallout(
        title: l10n.feedEnd,
        description: l10n.feedEndDescription,
        appearance: DsCalloutAppearance.outlined,
        primaryActionLabel: onCreateEvent == null ? null : l10n.feedCreateEvent,
        onPrimaryAction: onCreateEvent,
      );
    }
    if (loadMoreFailed) {
      return Column(
        spacing: DsSpacing.spacing8,
        children: [
          Text(
            l10n.feedLoadMoreFailed,
            style: context.dsText.bodyMedium?.copyWith(
              color: context.dsColors.onSurfaceVariant,
            ),
          ),
          DsButton(
            label: l10n.feedRetry,
            type: DsButtonType.outlined,
            size: DsButtonSize.small,
            expand: false,
            onPressed: onLoadMore,
          ),
        ],
      );
    }
    return _LoadMoreTrigger(
      onLoadMore: isLoadingMore ? null : onLoadMore,
      child: const Center(
        child: DsProgress(type: DsProgressType.circular),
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
