import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The banner at the top of the feed while the non-personalized feed is on
/// (BRQ-03 S2): "Feed by time" with "Back to my feed", which turns the mode
/// off. Needs a [FeedModeBloc] above it.
class FeedModeBanner extends StatelessWidget {
  const FeedModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<FeedModeBloc>().state;
    if (state.mode != FeedMode.nonPersonalized) {
      return const SizedBox.shrink();
    }
    return KezinBanner(
      title: l10n.feedModeBannerTitle,
      message: l10n.feedModeBannerMessage,
      primaryActionLabel: l10n.feedModeBannerAction,
      onPrimaryAction: state.saving
          ? null
          : () => context.read<FeedModeBloc>().add(
              const FeedModeEvent.toggled(nonPersonalized: false),
            ),
    );
  }
}
