import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/helpers/feed_greeting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

/// The top of the Feed tab (BRQ-03 S1 step 6): the greeting by the hour in
/// Almaty with the user's first name (a guest gets no name) and the name of
/// the city the feed shows (the city of the filters, else the city the feed
/// already uses). The city is not tappable: the filters change it. Needs a
/// [FeedFiltersBloc] and a [FilterOptionsBloc] above it. [now] is the Almaty
/// wall clock; null reads it.
class FeedHeader extends StatelessWidget {
  const FeedHeader({this.now, super.key});

  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final options = context.watch<FilterOptionsBloc>().state.options;
    final cityId =
        context.select<FeedFiltersBloc, String?>(
          (bloc) => bloc.state.filters.cityId,
        ) ??
        options?.baseCityId;
    String? city;
    for (final candidate in options?.cities ?? const <CatalogCity>[]) {
      if (candidate.id == cityId) city = candidate.name;
    }
    final hour = (now ?? almatyNow()).hour;
    // The name below is read once per build: signing in or out rebuilds.
    CurrentViewerScope.watchUserId(context);
    return KezinMobileHeader(
      showLogo: false,
      greeting: feedGreeting(
        context.l10n,
        hour,
        name: context.read<CurrentUserReader>().displayName,
      ),
      city: city,
    );
  }
}
