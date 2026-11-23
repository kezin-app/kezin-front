import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma frame `Label Row`: the persistent label and the optional required
/// asterisk, 4 apart. The label wraps; it is excluded from semantics because
/// the input announces it as its own name.
class KezinFieldLabel extends StatelessWidget {
  const KezinFieldLabel({
    required this.label,
    required this.required,
    required this.style,
    required this.color,
    required this.requiredColor,
    super.key,
  });

  final String label;
  final bool required;
  final TextStyle? style;
  final Color color;
  final Color requiredColor;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      spacing: KezinSpacing.spacing4,
      children: [
        Flexible(
          child: Text(label, style: style?.copyWith(color: color)),
        ),
        if (required) Text('*', style: style?.copyWith(color: requiredColor)),
      ],
    ),
  );
}
