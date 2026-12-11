import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One label under the title of an event.
typedef EventPageHeaderLabel = ({String label, KezinStatusTone tone});

/// The title of an event and the labels under it (its state, category,
/// type, restriction), then the [notes] (the reason of a cancellation, of a
/// return to Draft, a locked type).
///
/// The event editor shows the same block in its editable mode:
/// [titlePlaceholder] draws the title as a hint of a title not set yet,
/// [titleError] adds a one-line message under it, and [trailing] is the
/// control that opens the block (an edit icon or «Добавить»).
class EventPageHeader extends StatelessWidget {
  const EventPageHeader({
    required this.title,
    this.labels = const [],
    this.notes = const [],
    this.titlePlaceholder = false,
    this.titleError,
    this.trailing,
    super.key,
  });

  final String title;
  final List<EventPageHeaderLabel> labels;
  final List<String> notes;
  final bool titlePlaceholder;
  final String? titleError;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final titleError = this.titleError;
    final trailing = this.trailing;
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        style: text.headlineSmall?.copyWith(
          color: titlePlaceholder ? scheme.onSurfaceVariant : scheme.onSurface,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing24,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing4,
          children: [
            if (trailing == null)
              heading
            else
              Row(
                spacing: KezinSpacing.spacing12,
                children: [
                  Expanded(child: heading),
                  trailing,
                ],
              ),
            if (titleError != null)
              Text(
                titleError,
                style: text.bodySmall?.copyWith(color: scheme.error),
              ),
          ],
        ),
        if (labels.isNotEmpty)
          Wrap(
            spacing: KezinSpacing.spacing8,
            runSpacing: KezinSpacing.spacing8,
            children: [
              for (final label in labels)
                KezinStatusLabel(label: label.label, tone: label.tone),
            ],
          ),
        for (final note in notes)
          Text(
            note,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }
}
