import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One label and value of `KezinCaseFacts`.
@immutable
class KezinCaseFact {
  const KezinCaseFact({
    required this.label,
    required this.value,
    this.isAlert = false,
  });

  /// "Category", "Reporter e-mail"; written by the caller.
  final String label;

  /// The value in the interface language, or the caller's dash.
  final String value;

  /// The value is drawn in the error colour (an overdue deadline); the
  /// text itself must still say so: colour is never the only cue.
  final bool isAlert;

  @override
  bool operator ==(Object other) =>
      other is KezinCaseFact &&
      other.label == label &&
      other.value == value &&
      other.isAlert == isAlert;

  @override
  int get hashCode => Object.hash(label, value, isAlert);
}

/// `Product/Desktop/Moderation/CaseFacts`: label and value pairs of the case
/// view of the Web Admin (admin app only), the label over the value, in as
/// many columns as fit [minColumnWidth] (BRQ-13 S1 step 3). Each pair is one
/// semantics node reading "label, value". Long values wrap and are never
/// cut.
class KezinCaseFacts extends StatelessWidget {
  const KezinCaseFacts({
    required this.facts,
    this.minColumnWidth = 240,
    super.key,
  });

  final List<KezinCaseFact> facts;
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final available = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : minColumnWidth;
      final columns = (available / minColumnWidth).floor().clamp(1, 4);
      final width =
          (available - (columns - 1) * KezinSpacing.spacing16) / columns;
      return Wrap(
        spacing: KezinSpacing.spacing16,
        runSpacing: KezinSpacing.spacing12,
        children: [
          for (final fact in facts)
            SizedBox(
              width: width,
              child: _Fact(fact: fact),
            ),
        ],
      );
    },
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.fact});

  final KezinCaseFact fact;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    return Semantics(
      container: true,
      label: '${fact.label}, ${fact.value}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing2,
          children: [
            Text(
              fact.label,
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            Text(
              fact.value,
              style: text.bodyMedium?.copyWith(
                color: fact.isAlert ? scheme.error : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
