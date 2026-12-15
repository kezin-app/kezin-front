import 'dart:async';

import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_load_state.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/search_empty_state.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/search_filter_row.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/search_idle_panel.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/search_results_list.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The search screen (BRQ-03 S4, UX-DR7): the field with Cancel, then the
/// recent and frequent queries, or the results under the filter row, or the
/// empty and error states. Needs a [SearchBloc], a [FeedFiltersBloc] and a
/// [FilterOptionsBloc] above it. An event opens through [onOpenEvent], an
/// organizer through [onOpenOrganizer].
class FeedSearchScreen extends StatefulWidget {
  const FeedSearchScreen({
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    required this.createFilterPanel,
    super.key,
  });

  final FutureOr<void> Function(String eventId) onOpenEvent;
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

  /// A recent or a frequent query was tapped: it goes to the field, and the
  /// keyboard makes room for the results.
  void _select(String text) {
    _controller.text = text;
    FocusScope.of(context).unfocus();
    _query(text, submitted: true);
  }

  /// Opens the event and, once its page closes, asks again for the results:
  /// the page may have changed the seats or the viewer's own status (NP-2).
  Future<void> _openEvent(String eventId) async {
    await widget.onOpenEvent(eventId);
    if (!mounted) return;
    if (context.read<SearchBloc>().state.isSearching) _query(_controller.text);
  }

  void _clear() {
    _controller.clear();
    _query('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searching = context.select<SearchBloc, bool>(
      (bloc) => bloc.state.isSearching,
    );
    // The results carry the viewer's saved events: ask again for the one who
    // just signed in or out.
    return ViewerChangeListener(
      onChanged: (context) {
        if (context.read<SearchBloc>().state.isSearching) {
          _query(_controller.text);
        }
      },
      child: Scaffold(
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
                KezinSearchHeader(
                  bar: KezinSearchBar(
                    placeholder: l10n.searchPlaceholder,
                    controller: _controller,
                    autofocus: true,
                    onChanged: _query,
                    onSubmitted: (text) => _query(text, submitted: true),
                  ),
                  cancelLabel: l10n.searchCancel,
                  onCancel: () => Navigator.of(context).maybePop(),
                ),
                if (searching)
                  SearchFilterRow(createPanel: widget.createFilterPanel),
                Expanded(
                  child: _SearchBody(
                    onSelect: _select,
                    onRetry: () => _query(_controller.text, submitted: true),
                    onClear: _clear,
                    onOpenEvent: _openEvent,
                    onOpenOrganizer: widget.onOpenOrganizer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody({
    required this.onSelect,
    required this.onRetry,
    required this.onClear,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
  });

  final ValueChanged<String> onSelect;
  final VoidCallback onRetry;
  final VoidCallback onClear;
  final FutureOr<void> Function(String eventId) onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SearchBloc>();
    final filters = context.watch<FeedFiltersBloc>().state.filters;
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        if (!state.isSearching) {
          return SearchIdlePanel(
            recents: state.recents,
            onSelected: onSelect,
            onRecentRemoved: (text) =>
                bloc.add(SearchEvent.recentRemoved(text)),
            onClearHistory: () => bloc.add(const SearchEvent.recentsCleared()),
          );
        }
        return switch (state.status) {
          ErrorStateStatus(:final failure) => FeedLoadState(
            failure: failure,
            retrying: state.isRetrying,
            onRetry: onRetry,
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
              bloc.add(SearchEvent.resultOpened(state.query));
              return onOpenEvent(id);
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
