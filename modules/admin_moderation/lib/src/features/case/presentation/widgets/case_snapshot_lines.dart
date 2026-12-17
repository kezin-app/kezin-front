import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A titled list of text lines of a snapshot; [emphasized] marks lines in
/// bold (the reported message).
class CaseSnapshotLines extends StatelessWidget {
  const CaseSnapshotLines({
    required this.title,
    required this.lines,
    this.emphasized = const [],
    super.key,
  });

  final String title;
  final List<String> lines;
  final List<bool> emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: DsSpacing.spacing4,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.dsTextEmphasized.labelLarge.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final (index, line) in lines.indexed)
            Text(
              line,
              style:
                  (index < emphasized.length && emphasized[index]
                          ? context.dsTextEmphasized.bodyMedium
                          : text.bodyMedium)
                      ?.copyWith(color: scheme.onSurface),
            ),
        ],
      ),
    );
  }
}
