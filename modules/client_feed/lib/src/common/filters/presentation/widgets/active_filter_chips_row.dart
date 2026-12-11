import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/helpers/filter_labels.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The active filters as removable chips in one row that scrolls sideways
/// (BRQ-03 S3 step 3), after [leading] if any. Needs a [FeedFiltersBloc] and
/// a [FilterOptionsBloc] above it.
class ActiveFilterChipsRow extends StatelessWidget {
  const ActiveFilterChipsRow({
    this.leading,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final Widget? leading;

  /// Scrolls with the chips, so they reach the edges of the screen.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final chips = activeFilterChips(
      filters: context.watch<FeedFiltersBloc>().state.filters,
      options: context.watch<FilterOptionsBloc>().state.options,
      l10n: context.l10n,
      locale: Localizations.localeOf(context).languageCode,
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: KezinSpacing.spacing8,
        children: [
          ?leading,
          for (final chip in chips)
            KezinInputChip(
              label: chip.label,
              onRemoved: () => context.read<FeedFiltersBloc>().add(
                FeedFiltersEvent.applied(chip.without),
              ),
            ),
        ],
      ),
    );
  }
}
