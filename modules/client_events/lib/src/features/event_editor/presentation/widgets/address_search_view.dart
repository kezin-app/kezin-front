import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/address_search/address_search_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Address search with a map point (BRQ-04 S7.5, R6). When the search is
/// unavailable the typed address can still be used, without a point
/// (A21, BRQ-14 AC9).
class AddressSearchView extends StatelessWidget {
  const AddressSearchView({required this.onPicked, super.key});

  final ValueChanged<DraftLocation> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<AddressSearchBloc>();
    return BlocBuilder<AddressSearchBloc, AddressSearchState>(
      builder: (context, state) {
        final typed = state.query.trim();
        return ListView(
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          children: [
            KezinTextField(
              label: l10n.eventPlaceAddressLabel,
              placeholder: l10n.eventPlaceAddressHint,
              leadingIcon: KezinIcons.search,
              showClearButton: true,
              autofocus: true,
              onChanged: (value) =>
                  bloc.add(AddressSearchEvent.queryChanged(value)),
            ),
            const SizedBox(height: KezinSpacing.spacing16),
            if (state.unavailable) ...[
              KezinBanner(
                title: l10n.eventPlaceAddressUnavailableTitle,
                message: l10n.eventPlaceAddressUnavailableDescription,
                tone: KezinBannerTone.warning,
              ),
              const SizedBox(height: KezinSpacing.spacing16),
              KezinButton(
                label: l10n.eventPlaceUseTyped,
                onPressed: typed.isEmpty
                    ? null
                    : () => onPicked(DraftLocation(address: typed)),
              ),
            ] else if (state.status.isLoading)
              const KezinSkeleton()
            else if (state.status.isSuccess && state.results.isEmpty)
              KezinAnswerPage(
                status: KezinAnswerPageStatus.empty,
                illustration: StatusIllustration.empty,
                title: l10n.eventPlaceAddressNoResults,
                description: '',
              )
            else
              for (final result in state.results)
                AddressResultItem(
                  result: result,
                  onTap: () => onPicked(
                    DraftLocation(
                      address: result.text,
                      latitude: result.latitude,
                      longitude: result.longitude,
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

/// One address found by the search.
class AddressResultItem extends StatelessWidget {
  const AddressResultItem({
    required this.result,
    required this.onTap,
    super.key,
  });

  final AddressSuggestion result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => KezinListItem(
    label: result.label,
    description: result.text == result.label ? null : result.text,
    onTap: onTap,
  );
}
