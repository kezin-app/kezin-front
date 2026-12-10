import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The "Near you" entry of the feed (BRQ-03 S1 step 6, S6): a section header
/// whose subtitle says what "near you" is based on (the district the person
/// chose, the approximate position, or nothing yet) and whose action opens
/// the district picker ("Change district") or asks for the position
/// ("Show", with the explanation first). Needs a [NearYouBloc] above it.
class FeedNearYouSection extends StatelessWidget {
  const FeedNearYouSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<NearYouBloc>().state;
    final district = state.district;
    final hasSelection = state.location != null || district != null;
    final subtitle = state.location != null
        ? l10n.feedNearYouPoint
        : district != null
        ? l10n.feedNearYouDistrict(district.name)
        : l10n.feedNearYouNothing;
    return KezinSectionHeader(
      title: l10n.feedNearYouTitle,
      description: subtitle,
      actionLabel: hasSelection ? l10n.feedNearYouChange : l10n.feedNearYouShow,
      onAction: state.working
          ? null
          : () => context.read<NearYouBloc>().add(
              hasSelection
                  ? const NearYouEvent.districtChangeRequested()
                  : const NearYouEvent.tapped(),
            ),
    );
  }
}
