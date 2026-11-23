import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/FilterGroup`: one repeatable group of a filter panel — a
/// [title], an optional [helper] and the [content] slot (for example a list
/// of checkboxes, radios or a range), in a column with 12 gaps. Content
/// fills the width.
class KezinFilterGroup extends StatelessWidget {
  const KezinFilterGroup({
    required this.title,
    required this.content,
    this.helper,
    super.key,
  }) : assert(title != '', 'A filter group needs a title');

  /// Figma `Title`, `title/medium` in `On Surface`.
  final String title;

  /// Figma `Helper`, `body/small` in `On Surface Variant`; null is
  /// `Show helper=false`.
  final String? helper;

  /// Figma `Content`.
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final helper = this.helper;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: KezinSpacing.spacing12),
          Text(
            helper,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: KezinSpacing.spacing12),
        content,
      ],
    );
  }
}
