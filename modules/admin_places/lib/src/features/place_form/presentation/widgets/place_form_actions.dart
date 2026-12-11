import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_form_invalid_failure.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_save/place_save_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/extensions/place_form_labels_x.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_grid.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The bar under the scrolling form: why the last save failed, Cancel and
/// Save. It stays in view, so a long form is saved from anywhere.
class PlaceFormActions extends StatelessWidget {
  const PlaceFormActions({
    required this.save,
    required this.onSave,
    required this.onCancel,
    super.key,
  });

  final PlaceSaveState save;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = save.failure;
    final refused = failure != null && failure is! PlaceFormInvalidFailure;
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: PlaceFormGrid.maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing16,
          children: [
            const KezinDivider(),
            if (refused || save.issues.isNotEmpty)
              KezinBanner(
                tone: KezinBannerTone.error,
                title: l10n.placeFormSaveErrorTitle,
                message: refused
                    ? failure.placeFormMessage(l10n)
                    : l10n.placeFormIssuesSummary,
              ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: KezinSpacing.spacing8,
              runSpacing: KezinSpacing.spacing8,
              children: [
                KezinButton(
                  label: l10n.placesCancel,
                  type: KezinButtonType.text,
                  expand: false,
                  onPressed: onCancel,
                ),
                KezinButton(
                  label: l10n.placeFormSave,
                  expand: false,
                  loading: save.status.isLoading,
                  onPressed: onSave,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
