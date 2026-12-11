import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A titled group of fields of the place form, under a line that separates
/// it from the group before.
class PlaceFormSection extends StatelessWidget {
  const PlaceFormSection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: KezinSpacing.spacing16,
    children: [
      const Padding(
        padding: EdgeInsets.only(bottom: KezinSpacing.spacing8),
        child: KezinDivider(),
      ),
      Semantics(
        header: true,
        child: Text(
          title,
          style: context.kezinText.titleLarge?.copyWith(
            color: context.kezinColors.onSurface,
          ),
        ),
      ),
      ...children,
    ],
  );
}

/// The title of a part of a section, with what it is for close under it.
class PlaceFormSubheading extends StatelessWidget {
  const PlaceFormSubheading({
    required this.title,
    required this.description,
    super.key,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final text = context.kezinText;
    final scheme = context.kezinColors;
    return Padding(
      padding: const EdgeInsets.only(top: KezinSpacing.spacing8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing4,
        children: [
          Text(
            title,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          Text(
            description,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
