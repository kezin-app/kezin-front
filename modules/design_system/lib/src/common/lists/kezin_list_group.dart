import 'package:design_system/src/common/lists/internal/kezin_list_group_item.dart';
import 'package:design_system/src/common/lists/internal/kezin_list_group_note.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/ListGroup`: rows on one `Surface Container Low` surface with
/// Corner/Large, no gaps, an optional header and footer 8 away.
///
/// A 1 dp `Outline Variant` divider separates the rows, inset 16 from the
/// end and, from the start, to where the text of the row below begins
/// (after the leading tile of a `KezinGroupedRow` such as
/// `KezinSettingsRow` or `KezinListAction`); there is none after the last
/// row. The first and last rows round their state layer and focus ring to
/// the group corners. The group fills the width its parent gives; without
/// rows it draws nothing. For a long or lazily built list use
/// `KezinSliverListGroup`.
class KezinListGroup extends StatelessWidget {
  const KezinListGroup({
    required this.children,
    this.header,
    this.footer,
    this.rounded = false,
    this.fill,
    super.key,
  });

  /// Usually `KezinSettingsRow` and `KezinListAction`.
  final List<Widget> children;

  /// Figma `Title` of `Header`; null is `Show Header=false`.
  final String? header;

  /// Figma `Footer`; null is `Show Footer=false`.
  final String? footer;

  /// Corner/Extra-large instead of Corner/Large: half the height of a
  /// 56 row, so a one-row group is as round as a button.
  final bool rounded;

  /// The surface behind the rows; null is `Surface Container Low`.
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final header = this.header;
    final footer = this.footer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (header != null) ...[
          KezinListGroupNote(text: header, header: true),
          const SizedBox(height: KezinSpacing.spacing8),
        ],
        ClipRRect(
          borderRadius: rounded
              ? KezinShape.radiusExtraLarge
              : KezinShape.radiusLarge,
          child: ColoredBox(
            color: fill ?? context.kezinColors.surfaceContainerLow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < children.length; i++)
                  KezinListGroupItem(
                    index: i,
                    count: children.length,
                    rounded: rounded,
                    child: children[i],
                  ),
              ],
            ),
          ),
        ),
        if (footer != null) ...[
          const SizedBox(height: KezinSpacing.spacing8),
          KezinListGroupNote(text: footer, header: false),
        ],
      ],
    );
  }
}
