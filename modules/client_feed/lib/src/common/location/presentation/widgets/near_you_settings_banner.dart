import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Shown while location is denied permanently (BRQ-01 A17, BRQ-03 S6 step
/// 2): "Open settings", with the chosen district kept. Hidden otherwise.
class NearYouSettingsBanner extends StatelessWidget {
  const NearYouSettingsBanner({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<NearYouBloc, NearYouState, bool>(
        selector: (state) => state.settingsNeeded,
        builder: (context, needed) {
          if (!needed) return const SizedBox.shrink();
          final l10n = context.l10n;
          return KezinBanner(
            tone: KezinBannerTone.warning,
            title: l10n.nearYouSettingsTitle,
            message: l10n.nearYouSettingsMessage,
            primaryActionLabel: l10n.nearYouSettingsOpen,
            onPrimaryAction: () => context.read<NearYouBloc>().add(
              const NearYouEvent.settingsRequested(),
            ),
          );
        },
      );
}
