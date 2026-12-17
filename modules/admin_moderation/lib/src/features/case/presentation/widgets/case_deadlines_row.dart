import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// One named deadline of [CaseDeadlinesRow].
@immutable
class CaseNamedDeadline {
  const CaseNamedDeadline({required this.label, required this.deadline});

  /// "Legal deadline".
  final String label;
  final QueueDeadline deadline;
}

/// The deadlines of a case or an invitation file under its title, as the
/// server sent them, each under its name (BRQ-13 A2, R1, NFR-11). The only
/// place of the page that shows them.
class CaseDeadlinesRow extends StatelessWidget {
  const CaseDeadlinesRow({required this.deadlines, super.key});

  final List<CaseNamedDeadline> deadlines;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: DsSpacing.spacing40,
    runSpacing: DsSpacing.spacing16,
    children: [
      for (final CaseNamedDeadline(:label, :deadline) in deadlines)
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: DsSpacing.spacing4,
          children: [
            // The badge reads the name itself.
            ExcludeSemantics(
              child: Text(
                label,
                style: context.dsText.labelSmall?.copyWith(
                  color: context.dsColors.onSurfaceVariant,
                ),
              ),
            ),
            DeadlineBadge(
              deadlineLabel: label,
              relativeLabel: deadline.relativeLabel,
              absoluteLabel: deadline.absoluteLabel,
              tone: deadline.tone,
              markerLabel: deadline.markerLabel,
            ),
          ],
        ),
    ],
  );
}
