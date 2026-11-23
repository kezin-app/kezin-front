import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Header` / `Footer`: `body/small` in `On Surface Variant`, 16 from the
/// sides; the header is announced as a heading.
class KezinListGroupNote extends StatelessWidget {
  const KezinListGroupNote({
    required this.text,
    required this.header,
    super.key,
  });

  final String text;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final note = Padding(
      padding: const EdgeInsets.symmetric(horizontal: KezinSpacing.spacing16),
      child: Text(
        text,
        style: context.kezinText.bodySmall?.copyWith(
          color: context.kezinColors.onSurfaceVariant,
        ),
      ),
    );
    return header ? Semantics(header: true, child: note) : note;
  }
}
