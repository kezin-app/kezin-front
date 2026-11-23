import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Layout shared by the foundation pages: a heading, the Figma source of
/// the tokens and one tile per token.
class FoundationPage extends StatelessWidget {
  const FoundationPage({
    required this.heading,
    required this.source,
    required this.tiles,
    super.key,
  });

  final String heading;
  final String source;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(KezinSpacing.spacing24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: context.kezinTextEmphasized.headlineSmall),
        const SizedBox(height: KezinSpacing.spacing4),
        Text(
          source,
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: KezinSpacing.spacing16),
        ...tiles,
      ],
    ),
  );
}
