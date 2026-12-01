import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';
import 'package:client_feed/src/features/feed/presentation/helpers/feed_format.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// "Today", "Tomorrow", "This weekend" or "Later" before the first card of
/// the group (BRQ-03 S1).
class FeedGroupHeader extends StatelessWidget {
  const FeedGroupHeader({required this.group, super.key});

  final FeedTimeGroup group;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(top: KezinSpacing.spacing8),
      child: Text(
        timeGroupTitle(context, group),
        style: context.kezinText.titleLarge?.copyWith(
          color: context.kezinColors.onSurface,
        ),
      ),
    ),
  );
}
