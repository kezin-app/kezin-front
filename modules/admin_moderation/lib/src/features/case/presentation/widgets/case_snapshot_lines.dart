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
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing4,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.kezinTextEmphasized.labelLarge.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final (index, line) in lines.indexed)
            Text(
              line,
              style:
                  (index < emphasized.length && emphasized[index]
                          ? context.kezinTextEmphasized.bodyMedium
                          : text.bodyMedium)
                      ?.copyWith(color: scheme.onSurface),
            ),
        ],
      ),
    );
  }
}
