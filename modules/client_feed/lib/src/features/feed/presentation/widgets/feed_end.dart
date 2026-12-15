import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/feed_mode/presentation/widgets/feed_mode_switch.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_few_events_block.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_footer.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The feed is "few events" below this number (BRQ-03 S5).
const fewEventsLimit = 3;

/// The end of the loaded feed: while more pages exist the loader of the
/// next page; after the last page the non-personalized switch (S2) and, below
/// it, the few events block with the ways on (S5, AC8) or the end block
/// (A11).
///
/// A signed-in user sees the switch only while the mode is on (or its save
/// runs) and turns it on in Settings; a guest has no Settings, so for a
/// guest it always shows.
class FeedEnd extends StatelessWidget {
  const FeedEnd({
    required this.state,
    this.onCreateEvent,
    this.onWidenFilters,
    super.key,
  });

  final FeedState state;
  final VoidCallback? onCreateEvent;
  final VoidCallback? onWidenFilters;

  @override
  Widget build(BuildContext context) {
    final footer = FeedFooter(
      onCreateEvent: onCreateEvent,
      hasNext: state.hasNext,
      isLoadingMore: state.isLoadingMore,
      loadMoreFailed: state.loadMoreFailure != null,
      onLoadMore: () =>
          context.read<FeedBloc>().add(const FeedEvent.nextPageRequested()),
    );
    if (state.hasNext) return footer;
    // Fewer than 3 events on the last page: the block with the ways on
    // replaces the plain end.
    final fewEvents =
        !state.fromCache &&
        state.events.length < fewEventsLimit &&
        (onCreateEvent != null || onWidenFilters != null);
    CurrentViewerScope.watchUserId(context);
    final signedIn = context.read<CurrentUserReader>().userId != null;
    final showModeSwitch = context.select<FeedModeBloc, bool>(
      (bloc) =>
          !signedIn ||
          bloc.state.saving ||
          bloc.state.mode == FeedMode.nonPersonalized,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        if (showModeSwitch) const FeedModeSwitch(),
        if (fewEvents)
          FeedFewEventsBlock(
            onCreateEvent: onCreateEvent,
            onWidenFilters: onWidenFilters,
          )
        else
          footer,
      ],
    );
  }
}
