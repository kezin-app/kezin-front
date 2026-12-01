import 'package:client_feed/src/common/feed_mode/presentation/widgets/feed_mode_switch.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_list.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_load_state.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The feed of the Feed tab (BRQ-03 S1): the list, or its loading, offline,
/// error, rate limit and empty states. Needs a [FeedBloc] above it. A card
/// opens the event page, the organizer the profile route; both are asked of
/// the app through the callbacks. The non-personalized switch sits above all
/// states (BRQ-03 S2) and reloads the feed when a change is saved; it needs a
/// `FeedModeBloc` above it too.
class FeedBody extends StatelessWidget {
  const FeedBody({
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    super.key,
  });

  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            KezinSpacing.spacing16,
            KezinSpacing.spacing16,
            KezinSpacing.spacing16,
            0,
          ),
          child: FeedModeSwitch(
            onApplied: () =>
                context.read<FeedBloc>().add(const FeedEvent.retried()),
          ),
        ),
        Expanded(
          child: FeedContent(
            onOpenEvent: onOpenEvent,
            onOpenOrganizer: onOpenOrganizer,
          ),
        ),
      ],
    );
  }
}

/// The list or the state that replaces it.
class FeedContent extends StatelessWidget {
  const FeedContent({
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    super.key,
  });

  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedBloc, FeedState>(
      builder: (context, state) {
        void retry() => context.read<FeedBloc>().add(const FeedEvent.retried());
        if (state.events.isNotEmpty) {
          return FeedList(
            state: state,
            onOpenEvent: onOpenEvent,
            onOpenOrganizer: onOpenOrganizer,
          );
        }
        if (state.status.isSuccess) {
          return KezinStateView(
            title: context.l10n.feedEmptyTitle,
            description: context.l10n.feedEmptyDescription,
            actionLabel: context.l10n.feedRetry,
            onAction: retry,
          );
        }
        return FeedLoadState(
          failure: switch (state.status) {
            ErrorStateStatus(:final failure) => failure,
            _ => null,
          },
          onRetry: retry,
        );
      },
    );
  }
}
