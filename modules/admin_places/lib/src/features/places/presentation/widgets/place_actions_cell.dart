import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';

/// The actions cell of a place row: Edit and Archive or Restore as two buttons,
/// or behind the row menu when the table is [compact]. A role that cannot
/// manage places only gets View.
class PlaceActionsCell extends StatelessWidget {
  const PlaceActionsCell({
    required this.place,
    required this.canManage,
    required this.compact,
    required this.onOpen,
    required this.onChange,
    super.key,
  });

  final Place place;
  final bool canManage;
  final bool compact;
  final VoidCallback onOpen;

  /// Asks to archive or restore the place.
  final ValueChanged<PlaceState> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final target = place.isArchived ? PlaceState.active : PlaceState.archived;
    final changeLabel = place.isArchived
        ? l10n.placesRestore
        : l10n.placesArchive;
    if (canManage && compact) {
      return KezinTableCell.actions([
        KezinTableRowMenu(
          semanticLabel: l10n.placesActionsSemantics(place.name),
          items: [
            KezinMenuItem(label: l10n.placesEdit, onSelected: onOpen),
            KezinMenuItem(
              label: changeLabel,
              onSelected: () => onChange(target),
            ),
          ],
        ),
      ]);
    }
    return KezinTableCell.actions([
      KezinButton(
        label: canManage ? l10n.placesEdit : l10n.placesView,
        type: KezinButtonType.outlined,
        size: KezinButtonSize.small,
        expand: false,
        semanticLabel: canManage
            ? l10n.placesEditSemantics(place.name)
            : l10n.placesViewSemantics(place.name),
        onPressed: onOpen,
      ),
      if (canManage)
        KezinButton(
          label: changeLabel,
          type: KezinButtonType.outlined,
          size: KezinButtonSize.small,
          expand: false,
          semanticLabel: place.isArchived
              ? l10n.placesRestoreSemantics(place.name)
              : l10n.placesArchiveSemantics(place.name),
          onPressed: () => onChange(target),
        ),
    ]);
  }
}
