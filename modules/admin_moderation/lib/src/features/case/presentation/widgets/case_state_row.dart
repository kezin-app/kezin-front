import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// One named deadline of [CaseStateRow].
@immutable
class CaseStateDeadline {
  const CaseStateDeadline({required this.label, required this.deadline});

  /// "Legal deadline".
  final String label;
  final KezinQueueDeadline deadline;
}

/// The state of a case or an invitation file under its title: the status
/// and every deadline the server sent, each under its name and all on one
/// top line (BRQ-13 A2, R1, NFR-11). The only place of the page that shows
/// them.
class CaseStateRow extends StatelessWidget {
  const CaseStateRow({
    required this.statusLabel,
    required this.deadlines,
    super.key,
  });

  final String statusLabel;
  final List<CaseStateDeadline> deadlines;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: KezinSpacing.spacing40,
    runSpacing: KezinSpacing.spacing16,
    children: [
      _Named(
        label: context.l10n.caseFactStatus,
        child: KezinStatusLabel(label: statusLabel),
      ),
      for (final CaseStateDeadline(:label, :deadline) in deadlines)
        _Named(
          label: label,
          // The badge reads the name itself.
          excludeLabel: true,
          child: KezinDeadlineBadge(
            deadlineLabel: label,
            relativeLabel: deadline.relativeLabel,
            absoluteLabel: deadline.absoluteLabel,
            tone: deadline.tone,
            markerLabel: deadline.markerLabel,
          ),
        ),
    ],
  );
}

class _Named extends StatelessWidget {
  const _Named({
    required this.label,
    required this.child,
    this.excludeLabel = false,
  });

  final String label;
  final Widget child;
  final bool excludeLabel;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: KezinSpacing.spacing4,
    children: [
      ExcludeSemantics(
        excluding: excludeLabel,
        child: Text(
          label,
          style: context.kezinText.labelSmall?.copyWith(
            color: context.kezinColors.onSurfaceVariant,
          ),
        ),
      ),
      child,
    ],
  );
}
