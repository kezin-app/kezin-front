import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The space between the category chips and the list of the feed. While the
/// feed is refreshed it opens to make room for the refresh spinner, so the
/// spinner covers neither the chips nor the list. Needs a [FeedBloc] above it.
class FeedRefreshGap extends StatelessWidget {
  const FeedRefreshGap({super.key});

  @override
  Widget build(BuildContext context) {
    final refreshing = context.select<FeedBloc, bool>(
      (bloc) => bloc.state.isRefreshing,
    );
    return AnimatedContainer(
      duration: KezinMotion.durationMedium,
      curve: KezinMotion.easingStandard,
      height: refreshing ? KezinSpacing.spacing64 : KezinSpacing.spacing24,
    );
  }
}
