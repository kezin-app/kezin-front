import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One line of the facts: a 16 dp glyph and a wrapping `body/medium` text.
///
/// The event editor shows the same row in its editable mode: [placeholder]
/// draws the text as a hint of a value not set yet, [error] adds a one-line
/// message under it, and [trailing] is the control that opens the block
/// (an edit icon or «Добавить»).
class EventPageFactRow extends StatelessWidget {
  const EventPageFactRow({
    required this.icon,
    required this.text,
    this.placeholder = false,
    this.error,
    this.trailing,
    super.key,
  });

  final KezinIcons icon;
  final String text;
  final bool placeholder;
  final String? error;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final error = this.error;
    final trailing = this.trailing;
    return Row(
      crossAxisAlignment: trailing == null
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: KezinSpacing.spacing12,
      children: [
        KezinIcon(
          icon,
          size: KezinSize.icon,
          color: scheme.onSurfaceVariant,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing4,
            children: [
              Text(
                this.text,
                style: text.bodyMedium?.copyWith(
                  color: placeholder
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
              if (error != null)
                Text(
                  error,
                  style: text.bodySmall?.copyWith(color: scheme.error),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
