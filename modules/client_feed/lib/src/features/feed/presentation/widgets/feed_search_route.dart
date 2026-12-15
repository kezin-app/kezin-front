import 'dart:async';

import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the search screen over the main navigation (BRQ-03 S4 step 1). It
/// shares the applied filters and the option names of the feed beneath it.
abstract final class FeedSearchRoute {
  static Future<void> open(
    BuildContext context, {
    required SearchBloc Function() createSearch,
    required FilterPanelBloc Function() createFilterPanel,
    required FutureOr<void> Function(String eventId) onOpenEvent,
    required ValueChanged<String> onOpenOrganizer,
  }) {
    final filters = context.read<FeedFiltersBloc>();
    final options = context.read<FilterOptionsBloc>();
    final saves = context.read<FeedSaveBloc>();
    return Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => createSearch()),
            BlocProvider.value(value: filters),
            BlocProvider.value(value: options),
            BlocProvider.value(value: saves),
          ],
          child: FeedSearchScreen(
            createFilterPanel: createFilterPanel,
            onOpenEvent: onOpenEvent,
            onOpenOrganizer: onOpenOrganizer,
          ),
        ),
      ),
    );
  }
}
