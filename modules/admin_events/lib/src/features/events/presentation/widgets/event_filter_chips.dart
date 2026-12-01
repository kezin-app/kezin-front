import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One option of [EventFilterChips].
@immutable
class EventFilterChoice {
  const EventFilterChoice({required this.id, required this.label});

  final String id;
  final String label;
}

/// The choice chips of one single-choice filter group, in rows that wrap and
/// announced as one group named [semanticLabel] (the group title).
class EventFilterChips extends StatelessWidget {
  const EventFilterChips({
    required this.semanticLabel,
    required this.choices,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  final String semanticLabel;
  final List<EventFilterChoice> choices;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: Wrap(
      spacing: KezinSpacing.spacing8,
      runSpacing: KezinSpacing.spacing8,
      children: [
        for (final choice in choices)
          KezinChoiceChip(
            label: choice.label,
            selected: choice.id == selectedId,
            onSelected: () => onSelected(choice.id),
          ),
      ],
    ),
  );
}
