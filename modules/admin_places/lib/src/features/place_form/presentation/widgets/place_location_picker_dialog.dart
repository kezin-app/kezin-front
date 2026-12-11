import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_location_search/place_location_search_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator picks the map point of a place from an
/// address or a place name (BRQ-13 S6 step 1; BRQ-14 S3): search, the matches
/// as cards, then "Choose this place". Completes with the chosen
/// [PlaceLocation], or null when it is cancelled. The map layer is the
/// `KezinMapPreview`'s own "Map unavailable" until a map is wired; the point
/// is shown as coordinates in the form.
abstract final class PlaceLocationPickerDialog {
  static Future<PlaceLocation?> show(BuildContext context) {
    final bloc = context.read<PlaceLocationSearchBloc>();
    return showDialog<PlaceLocation>(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const _PlaceLocationPicker()),
    );
  }
}

class _PlaceLocationPicker extends StatefulWidget {
  const _PlaceLocationPicker();

  @override
  State<_PlaceLocationPicker> createState() => _PlaceLocationPickerState();
}

class _PlaceLocationPickerState extends State<_PlaceLocationPicker> {
  PlaceLocation? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The picker is the dialog surface itself, so no other card wraps it.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KezinSpacing.spacing24),
        // Without a map beside the search a narrow panel is enough.
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: KezinSize.productPanelWidth,
          ),
          child: BlocBuilder<PlaceLocationSearchBloc, PlaceLocationSearchState>(
            builder: (context, state) {
              final selected = _selected;
              final failure = state.failure;
              final status = failure != null
                  ? KezinLocationPickerStatus.error
                  : selected != null
                  ? KezinLocationPickerStatus.selected
                  : KezinLocationPickerStatus.search;
              return KezinDesktopLocationPicker(
                title: l10n.placeFormPickerTitle,
                target: KezinLocationPickerTarget.visit,
                status: status,
                search: KezinTextField(
                  label: l10n.placeFormPickerSearch,
                  placeholder: l10n.placeFormPickerSearchHint,
                  leadingIcon: KezinIcons.search,
                  onChanged: (query) => context
                      .read<PlaceLocationSearchBloc>()
                      .add(PlaceLocationSearchSubmittedEvent(query)),
                ),
                results: state.results.isEmpty
                    ? (state.query.trim().length >= 2 &&
                              !state.status.isLoading &&
                              failure == null
                          ? Text(l10n.placeFormPickerEmpty)
                          : null)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: KezinSpacing.spacing8,
                        children: [
                          for (final location in state.results)
                            KezinLocationCard(
                              title: location.name,
                              activityLabel: l10n.placeFormPickerCoordinates(
                                location.latitude.toStringAsFixed(4),
                                location.longitude.toStringAsFixed(4),
                              ),
                              address: location.address,
                              selected: _selected == location,
                              onTap: () => setState(() => _selected = location),
                            ),
                        ],
                      ),
                selectedLabel: l10n.placeFormPickerSelected,
                selectedName: selected?.name,
                selectedAddress: selected?.address,
                errorTitle: l10n.placeFormPickerErrorTitle,
                errorMessage: l10n.placeFormPickerErrorMessage,
                retryLabel: l10n.placesRetry,
                onRetry: () => context.read<PlaceLocationSearchBloc>().add(
                  PlaceLocationSearchSubmittedEvent(state.query),
                ),
                cancelLabel: l10n.placesCancel,
                onCancel: () => Navigator.of(context).pop(),
                confirmLabel: l10n.placeFormPickerChoose,
                onConfirm: selected == null
                    ? null
                    : () => Navigator.of(context).pop(selected),
              );
            },
          ),
        ),
      ),
    );
  }
}
