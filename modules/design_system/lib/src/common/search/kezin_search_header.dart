import 'package:design_system/src/common/actions/internal/kezin_cell_action_scope.dart';
import 'package:design_system/src/common/actions/kezin_button.dart';
import 'package:design_system/src/common/search/kezin_search_bar.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/widgets.dart';

/// The top of a full-screen search: the [bar] takes the width that the
/// Cancel button leaves. Cancel closes the search; with large text it takes at
/// most half of the width, so the field stays usable.
class KezinSearchHeader extends StatelessWidget {
  const KezinSearchHeader({
    required this.bar,
    required this.cancelLabel,
    required this.onCancel,
    super.key,
  });

  final KezinSearchBar bar;
  final String cancelLabel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: KezinSpacing.spacing16,
      top: KezinSpacing.spacing8,
      end: KezinSpacing.spacing8,
      bottom: KezinSpacing.spacing8,
    ),
    child: LayoutBuilder(
      builder: (context, constraints) => Row(
        spacing: KezinSpacing.spacing4,
        children: [
          Expanded(child: bar),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
            child: KezinCellActionScope(
              child: KezinButton(
                label: cancelLabel,
                type: KezinButtonType.text,
                expand: false,
                onPressed: onCancel,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
