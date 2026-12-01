import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The "Non-personalized feed" row above the feed (BRQ-03 S2): on orders by
/// start time only. A saved change calls [onApplied] so the feed reloads; a
/// failed save shows a snackbar and the switch goes back. Needs a
/// [FeedModeBloc] above it.
class FeedModeSwitch extends StatelessWidget {
  const FeedModeSwitch({required this.onApplied, super.key});

  final VoidCallback onApplied;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<FeedModeBloc, FeedModeState>(
      listenWhen: (previous, current) =>
          previous.appliedSerial != current.appliedSerial ||
          previous.failureSerial != current.failureSerial,
      listener: (context, state) {
        final failure = state.failure;
        if (failure != null) {
          KezinSnackbar.show(
            context,
            message: failure.messageTextOrDefault(context),
            tone: KezinSnackbarTone.error,
          );
        } else {
          onApplied();
        }
      },
      builder: (context, state) => KezinListGroup(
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
      ),
    );
  }
}
