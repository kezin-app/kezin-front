import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A titled group of read-only tags: the interests or the languages of a
/// profile, own or someone else's.
class ProfileTags extends StatelessWidget {
  const ProfileTags({required this.title, required this.tags, super.key});

  final String title;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing8,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.kezinText.titleMedium?.copyWith(
              color: context.kezinColors.onSurface,
            ),
          ),
        ),
        Wrap(
          spacing: KezinSpacing.spacing8,
          runSpacing: KezinSpacing.spacing8,
          children: [for (final tag in tags) KezinStatusLabel(label: tag)],
        ),
      ],
    );
  }
}
