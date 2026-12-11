import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';

/// The actions cell of a stop word row: Edit and Remove as two buttons, or
/// behind the row menu when the table is [compact].
class StopWordActionsCell extends StatelessWidget {
  const StopWordActionsCell({
    required this.term,
    required this.compact,
    required this.onEdit,
    required this.onRemove,
    super.key,
  });

  final String term;
  final bool compact;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (compact) {
      return KezinTableCell.actions([
        KezinTableRowMenu(
          semanticLabel: l10n.stopWordActionsSemantics(term),
          items: [
            KezinMenuItem(label: l10n.stopWordEdit, onSelected: onEdit),
            KezinMenuItem(
              label: l10n.stopWordRemove,
              destructive: true,
              separated: true,
              onSelected: onRemove,
            ),
          ],
        ),
      ]);
    }
    return KezinTableCell.actions([
      KezinButton(
        label: l10n.stopWordEdit,
        type: KezinButtonType.outlined,
        size: KezinButtonSize.small,
        expand: false,
        semanticLabel: l10n.stopWordEditSemantics(term),
        onPressed: onEdit,
      ),
      KezinButton(
        label: l10n.stopWordRemove,
        type: KezinButtonType.outlined,
        size: KezinButtonSize.small,
        expand: false,
        semanticLabel: l10n.stopWordRemoveSemantics(term),
        onPressed: onRemove,
      ),
    ]);
  }
}
