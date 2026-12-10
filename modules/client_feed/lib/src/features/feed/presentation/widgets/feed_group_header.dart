import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';
import 'package:client_feed/src/features/feed/presentation/helpers/feed_format.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "Today", "Tomorrow", "This weekend" or "Later" before the first card of
/// the group (BRQ-03 S1 step 6). "All" on the first three applies that date
/// as a filter; it is hidden on "Later" and while a date filter is set.
/// Needs a [FeedFiltersBloc] above it.
class FeedGroupHeader extends StatelessWidget {
  const FeedGroupHeader({required this.group, super.key});

  final FeedTimeGroup group;

  FeedDatePreset? get _preset => switch (group) {
    FeedTimeGroup.today => FeedDatePreset.today,
    FeedTimeGroup.tomorrow => FeedDatePreset.tomorrow,
    FeedTimeGroup.thisWeekend => FeedDatePreset.weekend,
    FeedTimeGroup.later => null,
  };

  @override
  Widget build(BuildContext context) {
    final filters = context.watch<FeedFiltersBloc>().state.filters;
    final preset = _preset;
    final showAll = preset != null && filters.date == null;
    return Padding(
      padding: const EdgeInsets.only(top: KezinSpacing.spacing8),
      child: KezinSectionHeader(
        title: timeGroupTitle(context, group),
        actionLabel: showAll ? context.l10n.feedAll : null,
        onAction: showAll
            ? () => context.read<FeedFiltersBloc>().add(
                FeedFiltersEvent.applied(filters.withDate(preset)),
              )
            : null,
      ),
    );
  }
}
