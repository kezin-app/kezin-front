import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_bar.dart';
import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
import 'package:client_feed/src/common/location/presentation/widgets/near_you_settings_banner.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_category_chips.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_mode_banner.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_entry.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_route.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_title.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What sits under the header and above every state of the feed (BRQ-03 S1
/// step 6): the title, the search and the filters (S3, S4), the banners of
/// the non-personalized feed (S2) and of the location settings (S6), and the
/// category chips.
class FeedIntro extends StatelessWidget {
  const FeedIntro({
    required this.signedIn,
    required this.createFilterPanel,
    required this.createSearch,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    super.key,
  });

  final bool signedIn;
  final FilterPanelBloc Function() createFilterPanel;
  final SearchBloc Function() createSearch;
  final FutureOr<void> Function(String eventId) onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  @override
  Widget build(BuildContext context) {
    final nonPersonalized = context.select<FeedModeBloc, bool>(
      (bloc) => bloc.state.mode == FeedMode.nonPersonalized,
    );
    final settingsNeeded = context.select<NearYouBloc, bool>(
      (bloc) => bloc.state.settingsNeeded,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        FeedTitle(signedIn: signedIn),
        FeedFilterBar(
          createPanel: createFilterPanel,
          field: FeedSearchEntry(
            onOpen: () => unawaited(
              FeedSearchRoute.open(
                context,
                createSearch: createSearch,
                createFilterPanel: createFilterPanel,
                onOpenEvent: onOpenEvent,
                onOpenOrganizer: onOpenOrganizer,
              ),
            ),
          ),
        ),
        if (nonPersonalized) const FeedModeBanner(),
        if (settingsNeeded) const NearYouSettingsBanner(),
        FeedCategoryChips(signedIn: signedIn),
      ],
    );
  }
}
