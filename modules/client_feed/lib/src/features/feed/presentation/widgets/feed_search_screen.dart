import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_bar.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_load_state.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/search_empty_state.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/search_idle_panel.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/search_results_list.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The search screen (BRQ-03 S4, UX-DR7): the field with Back, the active
/// filters, then the recent queries and popular categories, the results, or
/// the empty and error states. Needs a [SearchBloc], a [FeedFiltersBloc] and
/// a [FilterOptionsBloc] above it. An event opens through [onOpenEvent], an
/// organizer through [onOpenOrganizer]; a popular category becomes an
/// interest filter and closes the screen.
class FeedSearchScreen extends StatefulWidget {
  const FeedSearchScreen({
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    required this.createFilterPanel,
    super.key,
  });

  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  /// Builds the bloc of the filter sheet.
  final FilterPanelBloc Function() createFilterPanel;

  @override
  State<FeedSearchScreen> createState() => _FeedSearchScreenState();
}

class _FeedSearchScreenState extends State<FeedSearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<SearchBloc>().add(const SearchEvent.started());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _query(String text, {bool submitted = false}) => context
      .read<SearchBloc>()
      .add(SearchEvent.queryChanged(text: text, submitted: submitted));

  void _clear() {
    _controller.clear();
    _query('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: BlocListener<FeedFiltersBloc, FeedFiltersState>(
          listenWhen: (previous, current) =>
              previous.appliedSerial != current.appliedSerial,
          // Filters apply to the search too (BRQ-03 S4 step 3).
          listener: (context, state) {
            if (context.read<SearchBloc>().state.isSearching) {
              _query(_controller.text);
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(KezinSpacing.spacing16),
                child: Row(
                  spacing: KezinSpacing.spacing8,
                  children: [
                    KezinIconButton(
                      icon: KezinIcons.arrowBack,
                      semanticLabel: l10n.searchBack,
                      type: KezinButtonType.text,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: KezinSearchBar(
                        placeholder: l10n.searchPlaceholder,
                        controller: _controller,
                        autofocus: true,
                        onChanged: _query,
                        onSubmitted: (text) => _query(text, submitted: true),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KezinSpacing.spacing16,
                ),
                child: FeedFilterBar(createPanel: widget.createFilterPanel),
              ),
              Expanded(
                child: _SearchBody(
                  controller: _controller,
                  onQuery: _query,
                  onClear: _clear,
                  onOpenEvent: widget.onOpenEvent,
                  onOpenOrganizer: widget.onOpenOrganizer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody({
    required this.controller,
    required this.onQuery,
    required this.onClear,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
  });

  final TextEditingController controller;
  final void Function(String text, {bool submitted}) onQuery;
  final VoidCallback onClear;
  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SearchBloc>();
    final filters = context.watch<FeedFiltersBloc>().state.filters;
    final options = context.watch<FilterOptionsBloc>().state.options;
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        if (!state.isSearching) {
          return SearchIdlePanel(
            recents: state.recents,
            categories: options?.categories ?? const [],
            onRecentSelected: (text) {
              controller.text = text;
              onQuery(text, submitted: true);
            },
            onRecentRemoved: (text) =>
                bloc.add(SearchEvent.recentRemoved(text)),
            onClearHistory: () => bloc.add(const SearchEvent.recentsCleared()),
            onCategorySelected: (category) {
              final filtersBloc = context.read<FeedFiltersBloc>();
              filtersBloc.add(
                FeedFiltersEvent.applied(
                  filtersBloc.state.filters.withCategory(
                    category.id,
                    selected: true,
                  ),
                ),
              );
              Navigator.of(context).maybePop();
            },
          );
        }
        return switch (state.status) {
          ErrorStateStatus(:final failure) => FeedLoadState(
            failure: failure,
            retrying: state.isRetrying,
            onRetry: () => onQuery(controller.text, submitted: true),
          ),
          SuccessStateStatus() when state.events.isEmpty => SearchEmptyState(
            onClearSearch: onClear,
            onResetFilters: filters.isEmpty
                ? null
                : () => context.read<FeedFiltersBloc>().add(
                    const FeedFiltersEvent.applied(FeedFilters.empty),
                  ),
          ),
          SuccessStateStatus() => SearchResultsList(
            events: state.events,
            hasNext: state.hasNext,
            isLoadingMore: state.isLoadingMore,
            loadMoreFailed: state.loadMoreFailure != null,
            onLoadMore: () => bloc.add(const SearchEvent.nextPageRequested()),
            onOpenEvent: (id) {
              bloc.add(SearchEvent.resultOpened(controller.text));
              onOpenEvent(id);
            },
            onOpenOrganizer: onOpenOrganizer,
          ),
          _ => const Center(
            child: KezinProgress(type: KezinProgressType.circular),
          ),
        };
      },
    );
  }
}
