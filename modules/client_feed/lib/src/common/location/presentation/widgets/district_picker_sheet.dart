import 'package:client_feed/src/common/location/domain/entities/near_you_district.dart';
import 'package:client_feed/src/common/location/presentation/blocs/district_picker/district_picker_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The manual district choice shown when location is not available (BRQ-03
/// S6 step 2, AC11). Completes with the chosen district, or null
/// when the sheet was closed.
abstract final class DistrictPickerSheet {
  /// [create] builds the bloc that loads the districts of [cityId].
  static Future<NearYouDistrict?> show(
    BuildContext context, {
    required String cityId,
    required DistrictPickerBloc Function() create,
  }) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return DsBottomSheet.show<NearYouDistrict>(
      context,
      useRootNavigator: true,
      builder: (sheetContext) => BlocProvider<DistrictPickerBloc>(
        create: (_) => create()
          ..add(
            DistrictPickerEvent.started(
              cityId: cityId,
              languageCode: languageCode,
            ),
          ),
        child: _DistrictPickerBody(
          cityId: cityId,
          languageCode: languageCode,
        ),
      ),
    );
  }
}

class _DistrictPickerBody extends StatelessWidget {
  const _DistrictPickerBody({
    required this.cityId,
    required this.languageCode,
  });

  final String cityId;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DsBottomSheet<String>(
      title: l10n.districtPickerTitle,
      content: l10n.districtPickerDescription,
      child: BlocBuilder<DistrictPickerBloc, DistrictPickerState>(
        builder: (context, state) => switch (state.status) {
          ErrorStateStatus(:final failure) => DsStateView(
            illustration: failure is NoConnectionFailure
                ? StatusIllustration.offline
                : StatusIllustration.serverError,
            title: failure is NoConnectionFailure
                ? l10n.districtPickerOfflineTitle
                : l10n.districtPickerErrorTitle,
            description: failure.messageTextOrDefault(context),
            actionLabel: l10n.districtPickerRetry,
            actionLoading: state.isRetrying,
            onAction: () => context.read<DistrictPickerBloc>().add(
              DistrictPickerEvent.started(
                cityId: cityId,
                languageCode: languageCode,
              ),
            ),
          ),
          SuccessStateStatus() when state.districts.isEmpty => DsStateView(
            illustration: StatusIllustration.empty,
            title: l10n.districtPickerEmptyTitle,
            description: l10n.districtPickerEmptyDescription,
          ),
          SuccessStateStatus() => DsListGroup(
            children: [
              for (final district in state.districts)
                _DistrictRow(district: district),
            ],
          ),
          _ => Padding(
            padding: const EdgeInsets.symmetric(
              vertical: DsSpacing.spacing24,
            ),
            child: Center(
              child: DsProgress(
                type: DsProgressType.circular,
                semanticLabel: l10n.districtPickerLoading,
              ),
            ),
          ),
        },
      ),
    );
  }
}

class _DistrictRow extends StatelessWidget {
  const _DistrictRow({required this.district});

  final NearYouDistrict district;

  @override
  Widget build(BuildContext context) => DsListAction(
    title: district.name,
    icon: DsIcons.mapPin,
    onPressed: () => Navigator.of(context).pop(district),
  );
}
