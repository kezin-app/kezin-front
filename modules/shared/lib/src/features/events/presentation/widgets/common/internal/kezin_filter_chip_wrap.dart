import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/kezin_filter_option.dart';

/// The `Shared/Chip/Filter`s of a multi-choice filter group in rows that
/// wrap (gap 8), announced as one group named [semanticLabel] (the group
/// title); [onChanged] reports the id and its new selection.
class KezinFilterChipWrap extends StatelessWidget {
  const KezinFilterChipWrap({
    required this.semanticLabel,
    required this.options,
    required this.selectedIds,
    required this.onChanged,
    super.key,
  });

  final String semanticLabel;
  final List<KezinFilterOption> options;
  final Set<String> selectedIds;
  final void Function(String id, bool selected) onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: semanticLabel,
    child: Wrap(
      spacing: KezinSpacing.spacing8,
      runSpacing: KezinSpacing.spacing8,
      children: [
        for (final option in options)
          KezinFilterChip(
            label: option.label,
            selected: selectedIds.contains(option.id),
            onSelected: (selected) => onChanged(option.id, selected),
          ),
      ],
    ),
  );
}
