import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One line of the facts: a 16 dp glyph and a wrapping `body/medium` text.
class EventPageFactRow extends StatelessWidget {
  const EventPageFactRow({required this.icon, required this.text, super.key});

  final KezinIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: KezinSpacing.spacing12,
    children: [
      KezinIcon(
        icon,
        size: KezinSize.icon,
        color: context.kezinColors.onSurfaceVariant,
      ),
      Expanded(
        child: Text(
          text,
          style: context.kezinText.bodyMedium?.copyWith(
            color: context.kezinColors.onSurface,
          ),
        ),
      ),
    ],
  );
}
