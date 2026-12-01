import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/helpers/filter_labels.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_sheet.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The "Filters" button with the number of active filters, and the active
/// filters as removable chips (BRQ-03 S3 step 3). Needs a [FeedFiltersBloc]
/// and a [FilterOptionsBloc] above it. A failed save shows a snackbar.
class FeedFilterBar extends StatelessWidget {
  const FeedFilterBar({required this.createPanel, super.key});

  /// Builds the bloc of the filter sheet.
  final FilterPanelBloc Function() createPanel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    return BlocConsumer<FeedFiltersBloc, FeedFiltersState>(
      listenWhen: (previous, current) =>
          previous.failureSerial != current.failureSerial,
      listener: (context, state) {
        final failure = state.failure;
        if (failure == null) return;
        KezinSnackbar.show(
          context,
          message: failure.messageTextOrDefault(context),
          tone: KezinSnackbarTone.error,
        );
      },
      builder: (context, state) {
        final filters = state.filters;
        final count = filters.activeCount;
        final options = context.watch<FilterOptionsBloc>().state.options;
        final chips = activeFilterChips(
          filters: filters,
          options: options,
          l10n: l10n,
          locale: locale,
        );
        void apply(FeedFilters next) =>
            context.read<FeedFiltersBloc>().add(FeedFiltersEvent.applied(next));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing8,
          children: [
            KezinButton(
              label: count == 0
                  ? l10n.filtersButton
                  : l10n.filtersButtonCount(count),
              type: KezinButtonType.outlined,
              size: KezinButtonSize.small,
              leadingIcon: KezinIcons.filter,
              expand: false,
              onPressed: () async {
                final applied = await FeedFilterSheet.show(
                  context,
                  initial: filters,
                  create: createPanel,
                );
                if (applied != null && applied != filters) apply(applied);
              },
            ),
            if (chips.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: KezinSpacing.spacing8,
                  children: [
                    for (final chip in chips)
                      KezinInputChip(
                        label: chip.label,
                        onRemoved: () => apply(chip.without),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
