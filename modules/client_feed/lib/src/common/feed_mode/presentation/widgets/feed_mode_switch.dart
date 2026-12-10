import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The "Non-personalized feed" row at the end of the feed (BRQ-03 S2): on
/// orders by start time only. While a save runs the row shows its loading
/// state; the reload and the snackbars belong to the feed. Needs a
/// [FeedModeBloc] above it.
class FeedModeSwitch extends StatelessWidget {
  const FeedModeSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<FeedModeBloc>().state;
    return KezinListGroup(
      rounded: true,
      children: [
        KezinSettingsRow(
          title: l10n.feedModeTitle,
          description: l10n.feedModeDescription,
          accessory: KezinSettingsAccessory.toggle,
          selected: state.mode == FeedMode.nonPersonalized,
          loading: state.saving,
          onSwitchChanged: (on) => context.read<FeedModeBloc>().add(
            FeedModeEvent.toggled(nonPersonalized: on),
          ),
        ),
      ],
    );
  }
}
