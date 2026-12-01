import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// Under a feed of fewer than 3 events (BRQ-03 S5, AC8): "Create an event"
/// and "Widen filters". A null callback hides its action (no route yet, or
/// no filter to widen).
class FeedFewEventsBlock extends StatelessWidget {
  const FeedFewEventsBlock({
    this.onCreateEvent,
    this.onWidenFilters,
    super.key,
  });

  final VoidCallback? onCreateEvent;
  final VoidCallback? onWidenFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onCreateEvent = this.onCreateEvent;
    final onWidenFilters = this.onWidenFilters;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.feedFewTitle,
            textAlign: TextAlign.center,
            style: context.kezinText.titleMedium,
          ),
        ),
        Text(
          l10n.feedFewDescription,
          textAlign: TextAlign.center,
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurfaceVariant,
          ),
        ),
        if (onCreateEvent != null)
          KezinButton(label: l10n.feedCreateEvent, onPressed: onCreateEvent),
        if (onWidenFilters != null)
          KezinButton(
            label: l10n.feedWidenFilters,
            type: KezinButtonType.outlined,
            onPressed: onWidenFilters,
          ),
      ],
    );
  }
}
