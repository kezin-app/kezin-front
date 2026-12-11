import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/presentation/extensions/place_form_formatter.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The title of the place form and, for a place that exists, the date its
/// information was last confirmed with the 90-day flag (BRQ-13 S6 step 2).
class PlaceFormHeader extends StatelessWidget {
  const PlaceFormHeader({
    required this.onBack,
    super.key,
    this.place,
    this.onConfirm,
    this.confirming = false,
  });

  final PlaceDetails? place;
  final VoidCallback onBack;

  /// Sets the confirmation date to today without another change; null hides
  /// the action (a new, archived or read-only place).
  final VoidCallback? onConfirm;
  final bool confirming;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = this.place;
    final onConfirm = this.onConfirm;
    return KezinAdminPageHeader(
      onBack: onBack,
      backLabel: l10n.placeFormBack,
      title: place == null ? l10n.placeFormAddTitle : l10n.placeFormEditTitle,
      description: place == null
          ? null
          : PlaceFormFormatter(l10n).confirmation(place),
      labels: [
        if (place?.notChecked90Days ?? false)
          KezinStatusLabel(
            label: l10n.placeNotConfirmed90Days,
            tone: KezinStatusTone.warning,
          ),
      ],
      actions: [
        if (onConfirm != null)
          KezinButton(
            label: l10n.placeFormConfirm,
            type: KezinButtonType.outlined,
            loading: confirming,
            onPressed: onConfirm,
          ),
      ],
    );
  }
}
