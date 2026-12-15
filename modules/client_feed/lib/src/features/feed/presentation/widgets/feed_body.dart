import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_sheet.dart';
import 'package:client_feed/src/common/location/presentation/blocs/district_picker/district_picker_bloc.dart';
import 'package:client_feed/src/common/location/presentation/blocs/near_you/near_you_bloc.dart';
import 'package:client_feed/src/common/location/presentation/widgets/near_you_prompt_listener.dart';
import 'package:client_feed/src/common/popular_places/presentation/blocs/popular_places/popular_places_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed_save/feed_save_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_scroll_view.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The feed of the Feed tab (BRQ-03 S1): the list, or its loading, offline,
/// error, rate limit and empty states, under the header, the title, the
/// search and the chips, all in one scroll view. Needs a [FeedBloc] above
/// it. A card opens the event page, the organizer the profile route; both
/// are asked of the app through the callbacks. It reloads the feed when a
/// filter (S3), the feed mode (S2) or the "near you" selection (S6) changes,
/// and everything the server names when the interface language does (BRQ-14
/// AC2). It needs a `FeedModeBloc`, a `FeedFiltersBloc`, a
/// `FilterOptionsBloc`, a `PopularPlacesBloc` and a `NearYouBloc` above it too.
class FeedBody extends StatelessWidget {
  const FeedBody({
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    required this.createFilterPanel,
    required this.createSearch,
    required this.createDistrictPicker,
    this.onCreateEvent,
    this.onOpenPlace,
    this.onOpenAllPlaces,
    super.key,
  });

  final FutureOr<void> Function(String eventId) onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  /// Builds the bloc of the filter sheet.
  final FilterPanelBloc Function() createFilterPanel;

  /// Builds the bloc of the search screen.
  final SearchBloc Function() createSearch;

  /// Builds the bloc of the district picker of "near you".
  final DistrictPickerBloc Function() createDistrictPicker;

  /// "Create an event" (BRQ-04 S1): null while the create-event route is not
  /// registered, which hides the entry points (Story 103.7).
  final VoidCallback? onCreateEvent;

  /// Opens the page of a popular place (A12); null leaves its card static.
  final ValueChanged<String>? onOpenPlace;
  final VoidCallback? onOpenAllPlaces;

  @override
  Widget build(BuildContext context) {
    void reload() => context.read<FeedBloc>().add(const FeedEvent.retried());
    final cityId =
        context.select<FeedFiltersBloc, String?>(
          (bloc) => bloc.state.filters.cityId,
        ) ??
        context.select<FilterOptionsBloc, String?>(
          (bloc) => bloc.state.options?.baseCityId,
        ) ??
        '';
    // Signing in or out changes what the server answers and whose city, mode
    // and saved events apply (BRQ-01 S2, AC4).
    return ViewerChangeListener(
      onChanged: (context) {
        context.read<FeedBloc>().add(const FeedEvent.viewerChanged());
        context.read<FeedSaveBloc>().add(const FeedSaveEvent.reset());
        context.read<FeedModeBloc>().add(const FeedModeEvent.started());
        context.read<FilterOptionsBloc>().add(
          FilterOptionsEvent.started(
            languageCode: Localizations.localeOf(context).languageCode,
          ),
        );
        context.read<PopularPlacesBloc>().add(
          const PopularPlacesEvent.started(),
        );
      },
      child: NearYouPromptListener(
        cityId: cityId,
        createPickerBloc: createDistrictPicker,
        child: MultiBlocListener(
          listeners: [
            BlocListener<FeedFiltersBloc, FeedFiltersState>(
              listenWhen: (previous, current) =>
                  previous.appliedSerial != current.appliedSerial,
              listener: (context, state) => reload(),
            ),
            BlocListener<FeedModeBloc, FeedModeState>(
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
                  return;
                }
                reload();
                if (state.mode == FeedMode.nonPersonalized) {
                  KezinSnackbar.show(
                    context,
                    message: context.l10n.feedModeEnabled,
                  );
                }
              },
            ),
            BlocListener<NearYouBloc, NearYouState>(
              listenWhen: (previous, current) =>
                  previous.selection != current.selection,
              listener: (context, state) {
                context.read<FeedBloc>().add(
                  FeedEvent.nearYouChanged(state.selection),
                );
              },
            ),
            // The snackbar tells a choice of the person (a district picked, a
            // position allowed), not the selection read back at the start.
            BlocListener<NearYouBloc, NearYouState>(
              listenWhen: (previous, current) =>
                  previous.selection != current.selection &&
                  (previous.working || previous.prompt != NearYouPrompt.none),
              listener: (context, state) => KezinSnackbar.show(
                context,
                message: context.l10n.feedNearYouApplied,
              ),
            ),
          ],
          child: InterfaceLanguageListener(
            onChanged: (context, languageCode) {
              context.read<FeedBloc>().add(const FeedEvent.languageChanged());
              context.read<FilterOptionsBloc>().add(
                FilterOptionsEvent.started(languageCode: languageCode),
              );
              context.read<PopularPlacesBloc>().add(
                const PopularPlacesEvent.started(),
              );
              context.read<NearYouBloc>().add(
                NearYouEvent.languageChanged(
                  cityId: cityId,
                  languageCode: languageCode,
                ),
              );
            },
            child: FeedScrollView(
              createFilterPanel: createFilterPanel,
              createSearch: createSearch,
              onCreateEvent: onCreateEvent,
              onOpenPlace: onOpenPlace,
              onOpenAllPlaces: onOpenAllPlaces,
              onOpenEvent: (eventId) async {
                final feed = context.read<FeedBloc>();
                await onOpenEvent(eventId);
                // The page may have changed the seats or the viewer's own
                // status (a join): the cards ask again on return (NP-2).
                if (!feed.isClosed) feed.add(const FeedEvent.refreshed());
              },
              onOpenOrganizer: onOpenOrganizer,
              onWidenFilters: () => unawaited(
                FeedFilterSheet.openAndApply(
                  context,
                  create: createFilterPanel,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
